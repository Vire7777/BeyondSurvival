"""Local monetary boundary and stock-backed black market (experimental Lab)."""
from dataclasses import dataclass, field
@dataclass
class Boundary:
    accounts: dict
    inflows: dict = field(default_factory=dict)
    outflows: dict = field(default_factory=dict)
    stock: int = 0
    def enter(self, account, amount, reason):
        assert amount >= 0
        self.accounts[account] += amount
        self.inflows[reason] = self.inflows.get(reason,0)+amount
    def leave(self, account, amount, reason):
        assert amount >= 0
        if self.accounts[account]+1e-9 < amount: return False
        self.accounts[account] -= amount
        self.outflows[reason] = self.outflows.get(reason,0)+amount
        return True
    def import_wood(self, qty):
        assert isinstance(qty,int) and qty>=0
        if not self.leave('mafia',2*qty,'smuggling'): return False
        self.stock += qty
        return True
    def sell_wood(self, buyer, restricted=False):
        public=buyer=='public'
        cash=self.accounts['public'] if public else buyer.cash
        if self.stock<1 or cash<6: return False
        levy=2 if restricted and not public else 0
        if public: self.accounts['public']-=6
        else: buyer.cash-=6
        self.accounts['mafia']+=6-levy
        self.accounts['public']+=levy
        self.stock-=1
        return True
    def expected(self,initial):
        return initial+sum(self.inflows.values())-sum(self.outflows.values())
