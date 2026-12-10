"""Provisional weekly surplus policy, quantities in whole stock units."""
MATERIALS = (("wood", "R01", 2), ("metal", "R02", 3), ("stone", "R03", 1), ("fuel", "R04", 3))
def surplus(stock, capacity, allocation):
    return max(0, int(stock - capacity * allocation / 100 * .8))
def material_orders(stock, capacity, allocation, limit=40, protected=None):
    protected = protected or {}
    for key, resource, price in MATERIALS:
        reserve = max(capacity * allocation.get(resource, 0) / 100 * .8, protected.get(key, 0))
        qty = min(limit, max(0, int(stock.get(key, 0) - reserve)))
        if qty > 0:
            yield key, qty, price
            limit -= qty


def commercial_need(food, population, stock, capacity, allocation):
    """Potential weekly export revenue, before construction costs."""
    return min(40, max(0, int(food)-population*2))*2 + sum(qty*price for _,qty,price in material_orders(stock,capacity,allocation))
