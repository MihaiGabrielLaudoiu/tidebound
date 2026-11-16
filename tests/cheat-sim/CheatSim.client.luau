--!strict
--[[
  CheatSim — simula un *exploiter* contra tu propio servidor.

  NO se despliega: vive en tests/ (fuera de default.project.json, así que Rojo no
  la sincroniza). Se pega en Studio, en un cliente en Play (Test > Client).

  Un ejecutor de Roblox solo puede hacer 4 cosas. Todas están aquí:
    1. Ejecutar Luau arbitrario en el cliente (esto es este script).
    2. Leer/modificar lo replicado a su cliente (su personaje, su GUI, su cámara).
    3. Disparar cualquier Remote con cualquier argumento, a cualquier ritmo.
    4. Mover su propio personaje como quiera (CFrame/WalkSpeed replican al servidor).

  Uso: ejecuta los bloques uno a uno y mira la Output del SERVIDOR para ver qué
  aceptó. Lo que el servidor acepte, un exploiter real lo consigue igual.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer :: Player
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid") :: Humanoid
local root = character:WaitForChild("HumanoidRootPart") :: BasePart

local function remote(folderName: string, remoteName: string): RemoteEvent?
  local folder = ReplicatedStorage:FindFirstChild(folderName)
  local r = folder and folder:FindFirstChild(remoteName)
  return if r and r:IsA("RemoteEvent") then r else nil
end

local function log(tag: string, text: string)
  print(("[CheatSim][%s] %s"):format(tag, text))
end

-- ─────────────────────────────────────────────────────────────────────────────
-- 1. Forjar argumentos en UseAbility (capa de validación de tipos)
-- ─────────────────────────────────────────────────────────────────────────────
local function testAbilityArgs()
  local useAbility = remote("CombatRemotes", "UseAbility")
  if not useAbility then
    return log("args", "UseAbility no existe todavía")
  end
  local payloads: { any } = {
    nil, -- sin args
    123,
    {},
    string.rep("A", 5000),
    "QuickStrike",
    "QuickStrike", -- 2 args cuando espera 1
    "BossOnlyNuke",
    "\0\1\2",
  }
  for _, payload in payloads do
    useAbility:FireServer(payload)
  end
  log("args", ("enviados %d payloads malformados"):format(#payloads))
end

-- ─────────────────────────────────────────────────────────────────────────────
-- 2. Flood (rate limit)
-- ─────────────────────────────────────────────────────────────────────────────
local function testFlood(count: number?)
  local useAbility = remote("CombatRemotes", "UseAbility")
  if not useAbility then
    return log("flood", "UseAbility no existe todavía")
  end
  local total = count or 2000
  for _ = 1, total do
    useAbility:FireServer("QuickStrike")
  end
  log("flood", ("disparado %d veces en un frame (límite declarado: 8/s)"):format(total))
end

-- ─────────────────────────────────────────────────────────────────────────────
-- 3. Suplantar el gate de PvP (atributo en el propio personaje)
--    CombatService confía en character:GetAttribute("DuelOpponentUserId").
--    Los atributos que el cliente pone en su personaje SÍ replican al servidor.
-- ─────────────────────────────────────────────────────────────────────────────
local function testDuelSpoof(victim: Player?)
  local target = victim or Players:FindFirstChild("Victim")
  if not target then
    return log("pvp", "pasa un Player como argumento: testDuelSpoof(Players.Otro)")
  end
  character:SetAttribute("DuelOpponentUserId", target.UserId)
  log("pvp", ("DuelOpponentUserId=%d falsificado; ahora lanza testAbilityArgs()"):format(target.UserId))
end

-- ─────────────────────────────────────────────────────────────────────────────
-- 4. Anular estados de gameplay puestos por el servidor
-- ─────────────────────────────────────────────────────────────────────────────
local function testStateSpoof()
  character:SetAttribute("Stunned", false)
  character:SetAttribute("LastDamagerUserId", player.UserId)
  humanoid.WalkSpeed = 200
  humanoid.JumpPower = 250
  humanoid.JumpHeight = 120
  log("state", "Stunned=false, WalkSpeed=200, JumpPower=250 (replican al servidor)")
end

-- ─────────────────────────────────────────────────────────────────────────────
-- 5. Teleport — mueve el personaje a donde quieras sin caminar
--    Todo chequeo de distancia basado en root.Position es inútil sin esto.
-- ─────────────────────────────────────────────────────────────────────────────
local function testTeleport(destination: Vector3)
  root.CFrame = CFrame.new(destination)
  log("tp", ("teletransportado a %s"):format(tostring(destination)))
end

-- ─────────────────────────────────────────────────────────────────────────────
-- 6. Dig del tesoro sin pista y desde el aire
-- ─────────────────────────────────────────────────────────────────────────────
local function testDig()
  local dig = remote("QuestRemotes", "Dig")
  if not dig then
    return log("dig", "Dig no existe todavía")
  end
  dig:FireServer("SunkenCache")
  dig:FireServer("SunkenCache") -- doble disparo en el mismo frame
  dig:FireServer(string.rep("X", 1000))
  dig:FireServer({})
  log("dig", "4 Dig disparados (1 válido + doble + basura)")
end

-- ─────────────────────────────────────────────────────────────────────────────
-- 7. Duplicar recompensas por doble disparo de cualquier remote con premio
-- ─────────────────────────────────────────────────────────────────────────────
local function testDoubleFire(folderName: string, remoteName: string, arg: any)
  local r = remote(folderName, remoteName)
  if not r then
    return log("dup", ("%s.%s no existe"):format(folderName, remoteName))
  end
  r:FireServer(arg)
  r:FireServer(arg)
  log("dup", ("%s.%s x2 en el mismo frame"):format(folderName, remoteName))
end

-- ─────────────────────────────────────────────────────────────────────────────
-- 8. Duelo: wager ajeno / por debajo de tus items
-- ─────────────────────────────────────────────────────────────────────────────
local function testDuelWager()
  local request = remote("DuelRemotes", "RequestDuel")
  local response = remote("DuelRemotes", "RespondDuel")
  if not request or not response then
    return log("duel", "remotes de duelo no existen todavía")
  end
  local other = Players:GetPlayers()[2]
  if other then
    request:FireServer(other, { SunkenCache = 999999 })
  end
  request:FireServer(nil, {})
  response:FireServer(0, true, { SunkenCache = -5 })
  response:FireServer(player.UserId, true, {})
  log("duel", "wager imposible, target nil, self-duel y autoaceptación enviados")
end

-- ─────────────────────────────────────────────────────────────────────────────
-- Runner: prepara todo y expone las funciones para llamarlas a mano
-- ─────────────────────────────────────────────────────────────────────────────
getgenv = getgenv or function(): any
  return nil
end

log("init", ("personaje=%s humanoid=%s"):format(character.Name, tostring(humanoid.Health)))
log("init", "ejecuta: testAbilityArgs() testFlood() testDuelSpoof(otro) testStateSpoof() testDig() testDuelWager()")
log("init", "teleport manual: testTeleport(Vector3.new(420, 8, -215))")

humanoid.Died:Connect(function()
  warn("[CheatSim] moriste — revisa si el servidor te dejó morir en zona segura")
end)

if RunService:IsServer() then
  warn("[CheatSim] este script debe correr en el CLIENTE")
end
