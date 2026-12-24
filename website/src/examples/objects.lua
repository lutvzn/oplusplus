local Account = {}
Account.__index = Account

function Account.new(owner)
  return setmetatable({ owner = owner, balance = 0 }, Account)
end

function Account:deposit(n)
  assert(n > 0, "the amount must be positive")
  self.balance = self.balance + n
  return self
end

local a = Account.new("Ada"):deposit(100):deposit(50)
print(a.owner, a.balance)
print(pcall(a.deposit, a, -1))
