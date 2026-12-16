--!strict
local limit = 1000000000
local function valid(n: number): boolean
	return type(n) == "number" and n >= 0 and n <= limit and n % 1 == 0
end

type Wallet = {gold: number, essence: number}
local function change(wallet: Wallet, key: string, amount: number, sign: number): boolean
	if (key ~= "gold" and key ~= "essence") or not valid(amount) or amount == 0 then return false end
	local old = if key == "gold" then wallet.gold else wallet.essence
	if not valid(old) then return false end
	local balance = old + sign * amount
	if not valid(balance) then return false end
	if key == "gold" then wallet.gold = balance else wallet.essence = balance end
	return true
end

return table.freeze({
	valid = valid,
	grant = function(w: Wallet, key: string, amount: number) return change(w, key, amount, 1) end,
	spend = function(w: Wallet, key: string, amount: number) return change(w, key, amount, -1) end,
})
