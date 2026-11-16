--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local DataService = require(ServerScriptService.Server.Data.DataService)
local WagerTransfer = require(script.Parent.WagerTransfer)

local MAX_LEVEL = 100
local REQUEST_INTERVAL = 1
local REQUEST_TIMEOUT = 30
local REMOTE_FOLDER = "DuelRemotes"
local REQUEST_REMOTE = "RequestDuel"
local RESPONSE_REMOTE = "RespondDuel"
local INVITATION_REMOTE = "DuelInvitation"
local UPDATE_REMOTE = "DuelUpdate"

type Duel = {
  first: Player,
  second: Player,
  firstWager: { [string]: number },
  secondWager: { [string]: number },
  connections: { RBXScriptConnection },
  finished: boolean,
}

local DuelService = {}
local duelsByPlayer: { [Player]: Duel } = {}
local lastRequest: { [Player]: number } = {}
local lastResponse: { [Player]: number } = {}
local pendingRequests: { [Player]: { target: Player, wager: { [string]: number }, expiresAt: number } } =
  {}
local connections: { RBXScriptConnection } = {}
local started = false
local invitationRemote: RemoteEvent? = nil
local updateRemote: RemoteEvent? = nil

local function validWager(wager: any, inventory: any): boolean
  if typeof(wager) ~= "table" or typeof(inventory) ~= "table" then
    return false
  end
  local entries = 0
  for itemId, count in wager do
    entries += 1
    if
      entries > 20
      or typeof(itemId) ~= "string"
      or #itemId == 0
      or #itemId > 60
      or typeof(count) ~= "number"
      or count % 1 ~= 0
      or count <= 0
      or typeof(inventory[itemId]) ~= "number"
      or inventory[itemId] < count
    then
      return false
    end
  end
  return true
end

local function eligible(player: Player): boolean
  local data = DataService.Get(player)
  return data ~= nil and data.Level == MAX_LEVEL
end

local function disconnectDuel(duel: Duel)
  for _, connection in duel.connections do
    connection:Disconnect()
  end
  table.clear(duel.connections)
  duelsByPlayer[duel.first] = nil
  duelsByPlayer[duel.second] = nil
  for _, player in { duel.first, duel.second } do
    local character = player.Character
    if character then
      character:SetAttribute("DuelOpponentUserId", nil)
    end
  end
end

local function finish(duel: Duel, winner: Player?)
  if duel.finished then
    return
  end
  duel.finished = true
  disconnectDuel(duel)
  if updateRemote then
    local winnerId = if winner then winner.UserId else nil
    if duel.first:IsDescendantOf(Players) then
      updateRemote:FireClient(duel.first, "Ended", winnerId)
    end
    if duel.second:IsDescendantOf(Players) then
      updateRemote:FireClient(duel.second, "Ended", winnerId)
    end
  end
  if not winner then
    return
  end

  local firstData = DataService.Get(duel.first)
  local secondData = DataService.Get(duel.second)
  if not firstData or not secondData then
    return
  end
  local firstPermanent = if typeof(firstData.PermanentFruits) == "table"
    then firstData.PermanentFruits
    else {}
  local secondPermanent = if typeof(secondData.PermanentFruits) == "table"
    then secondData.PermanentFruits
    else {}
  local firstWager = table.clone(duel.firstWager)
  local secondWager = table.clone(duel.secondWager)
  for itemId in firstWager do
    if firstPermanent[itemId] == true then
      firstWager[itemId] = nil
    end
  end
  for itemId in secondWager do
    if secondPermanent[itemId] == true then
      secondWager[itemId] = nil
    end
  end

  local originalFirstInventory = firstData.Inventory
  local originalSecondInventory = secondData.Inventory
  local transferredFirst, transferredSecond =
    WagerTransfer.Transfer(firstData.Inventory, firstWager, secondData.Inventory, secondWager)
  if not transferredFirst or not transferredSecond then
    return
  end
  local firstUpdated = DataService.Update(duel.first, function(data)
    data.Inventory = transferredFirst
  end)
  if not firstUpdated then
    return
  end
  local secondUpdated = DataService.Update(duel.second, function(data)
    data.Inventory = transferredSecond
  end)
  if not secondUpdated then
    DataService.Update(duel.first, function(data)
      data.Inventory = originalFirstInventory
    end)
    DataService.Update(duel.second, function(data)
      data.Inventory = originalSecondInventory
    end)
  end
end

local function livingHumanoid(player: Player): Humanoid?
  local character = player.Character
  local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
  if humanoid and humanoid.Health > 0 then
    return humanoid
  end
  return nil
end

local function clearExpiredRequest(player: Player, now: number)
  local pending = pendingRequests[player]
  if pending and pending.expiresAt <= now then
    pendingRequests[player] = nil
    local counterpart = pendingRequests[pending.target]
    if counterpart and counterpart.target == player then
      pendingRequests[pending.target] = nil
    end
  end
end

local function requestDuel(player: Player, target: any, wager: any)
  local now = os.clock()
  clearExpiredRequest(player, now)
  if typeof(target) == "Instance" and target:IsA("Player") then
    clearExpiredRequest(target, now)
  end
  if now - (lastRequest[player] or 0) < REQUEST_INTERVAL then
    return
  end
  lastRequest[player] = now
  if
    typeof(target) ~= "Instance"
    or not target:IsA("Player")
    or target == player
    or not target:IsDescendantOf(Players)
    or duelsByPlayer[player]
    or duelsByPlayer[target]
    or pendingRequests[player]
    or pendingRequests[target]
    or not eligible(player)
    or not eligible(target)
  then
    return
  end
  local data = DataService.Get(player)
  if not data or not validWager(wager, data.Inventory) then
    return
  end
  pendingRequests[player] =
    { target = target, wager = table.clone(wager), expiresAt = now + REQUEST_TIMEOUT }
  pendingRequests[target] = { target = player, wager = {}, expiresAt = now + REQUEST_TIMEOUT }
  if invitationRemote then
    invitationRemote:FireClient(target, player.UserId, table.clone(wager))
  end
end

local function respondDuel(player: Player, requesterId: any, accept: any, wager: any)
  local now = os.clock()
  if now - (lastResponse[player] or 0) < REQUEST_INTERVAL then
    return
  end
  lastResponse[player] = now
  if typeof(requesterId) ~= "number" or typeof(accept) ~= "boolean" then
    return
  end
  local requester = Players:GetPlayerByUserId(requesterId)
  if requester then
    clearExpiredRequest(requester, now)
  end
  clearExpiredRequest(player, now)
  local pending = if requester then pendingRequests[requester] else nil
  local responsePending = pendingRequests[player]
  if
    not requester
    or not pending
    or pending.target ~= player
    or pending.expiresAt < os.clock()
    or not responsePending
    or responsePending.target ~= requester
  then
    return
  end
  pendingRequests[requester] = nil
  pendingRequests[player] = nil
  if not accept or not eligible(player) or not eligible(requester) then
    return
  end
  local firstData = DataService.Get(requester)
  local secondData = DataService.Get(player)
  if
    not firstData
    or not secondData
    or not validWager(pending.wager, firstData.Inventory)
    or not validWager(wager, secondData.Inventory)
  then
    return
  end
  local firstWager = pending.wager
  local firstHumanoid = livingHumanoid(requester)
  local secondHumanoid = livingHumanoid(player)
  if not firstHumanoid or not secondHumanoid then
    return
  end
  local duel: Duel = {
    first = requester,
    second = player,
    firstWager = firstWager,
    secondWager = wager,
    connections = {},
    finished = false,
  }
  duelsByPlayer[requester] = duel
  duelsByPlayer[player] = duel
  if requester.Character then
    requester.Character:SetAttribute("DuelOpponentUserId", player.UserId)
  end
  if player.Character then
    player.Character:SetAttribute("DuelOpponentUserId", requester.UserId)
  end
  table.insert(
    duel.connections,
    firstHumanoid.Died:Connect(function()
      finish(duel, player)
    end)
  )
  table.insert(
    duel.connections,
    secondHumanoid.Died:Connect(function()
      finish(duel, requester)
    end)
  )
  if updateRemote then
    updateRemote:FireClient(requester, "Started", player.UserId)
    updateRemote:FireClient(player, "Started", requester.UserId)
  end
end

local function clearPlayer(player: Player)
  local duel = duelsByPlayer[player]
  if duel then
    finish(duel, nil)
  end
  local pending = pendingRequests[player]
  if pending then
    pendingRequests[pending.target] = nil
  end
  pendingRequests[player] = nil
  lastRequest[player] = nil
  lastResponse[player] = nil
end

function DuelService.Start()
  if started then
    return
  end
  started = true
  local folder = ReplicatedStorage:FindFirstChild(REMOTE_FOLDER) or Instance.new("Folder")
  folder.Name = REMOTE_FOLDER
  folder.Parent = ReplicatedStorage
  assert(folder:IsA("Folder"), "DuelRemotes must be a Folder")
  local request = folder:FindFirstChild(REQUEST_REMOTE) or Instance.new("RemoteEvent")
  request.Name = REQUEST_REMOTE
  request.Parent = folder
  local response = folder:FindFirstChild(RESPONSE_REMOTE) or Instance.new("RemoteEvent")
  response.Name = RESPONSE_REMOTE
  response.Parent = folder
  assert(request:IsA("RemoteEvent"), "RequestDuel must be a RemoteEvent")
  assert(response:IsA("RemoteEvent"), "RespondDuel must be a RemoteEvent")
  local invitation = folder:FindFirstChild(INVITATION_REMOTE) or Instance.new("RemoteEvent")
  invitation.Name = INVITATION_REMOTE
  invitation.Parent = folder
  assert(invitation:IsA("RemoteEvent"), "DuelInvitation must be a RemoteEvent")
  local update = folder:FindFirstChild(UPDATE_REMOTE) or Instance.new("RemoteEvent")
  update.Name = UPDATE_REMOTE
  update.Parent = folder
  assert(update:IsA("RemoteEvent"), "DuelUpdate must be a RemoteEvent")
  invitationRemote = invitation
  updateRemote = update
  table.insert(connections, request.OnServerEvent:Connect(requestDuel))
  table.insert(connections, response.OnServerEvent:Connect(respondDuel))
  table.insert(connections, Players.PlayerRemoving:Connect(clearPlayer))
end

function DuelService.Stop()
  if not started then
    return
  end
  started = false
  for _, connection in connections do
    connection:Disconnect()
  end
  table.clear(connections)
  for _, duel in duelsByPlayer do
    finish(duel, nil)
  end
  table.clear(lastRequest)
  table.clear(lastResponse)
  table.clear(pendingRequests)
  invitationRemote = nil
  updateRemote = nil
end

return DuelService
