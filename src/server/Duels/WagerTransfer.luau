--!strict

local WagerTransfer = {}

type Inventory = { [string]: number }
type Wager = { [string]: number }

local function copy(inventory: Inventory): Inventory
  local result: Inventory = {}
  for itemId, count in inventory do
    result[itemId] = count
  end
  return result
end

local function apply(inventory: Inventory, wager: Wager): boolean
  for itemId, count in wager do
    if
      typeof(itemId) ~= "string"
      or #itemId == 0
      or typeof(count) ~= "number"
      or count % 1 ~= 0
      or count <= 0
      or (inventory[itemId] or 0) < count
    then
      return false
    end
  end
  for itemId, count in wager do
    local remaining = (inventory[itemId] or 0) - count
    if remaining == 0 then
      inventory[itemId] = nil
    else
      inventory[itemId] = remaining
    end
  end
  return true
end

function WagerTransfer.Transfer(
  firstInventory: Inventory,
  firstWager: Wager,
  secondInventory: Inventory,
  secondWager: Wager
): (Inventory?, Inventory?)
  local firstResult = copy(firstInventory)
  local secondResult = copy(secondInventory)
  if not apply(firstResult, firstWager) or not apply(secondResult, secondWager) then
    return nil, nil
  end
  for itemId, count in firstWager do
    secondResult[itemId] = (secondResult[itemId] or 0) + count
  end
  for itemId, count in secondWager do
    firstResult[itemId] = (firstResult[itemId] or 0) + count
  end
  return firstResult, secondResult
end

return WagerTransfer
