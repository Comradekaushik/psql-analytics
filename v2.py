from __future__ import annotations

from datetime import datetime, timedelta


class Purchases:
    def __init__(self) -> None:
        self._purchases = {}

    def add(self, purchase_date, value) -> None:
        # XXX: Not great. Always allocates. Better to update if necessary
        self._purchases[purchase_date] = max(
            self._purchases.get(purchase_date, -1), value
        )

    def get_max_value_between(self, period: Period):
        # TODO: Need to catch exception in case of no dates in window
        return max(v for k, v in self._purchases if period.contains(k))


class Period:
    def __init__(self, start, end) -> None:
        self.start = start
        self.end = end

    def contains(self, the_date) -> bool:
        return self.start <= the_date < self.end

    def __len__(self):
        return (self.end - self.start).days

    def make_range(self):
        return (self.start + timedelta(days=ix) for ix in range(len(self)))

    @classmethod
    def from_pov(cls, pov, n_days):
        other = pov + timedelta(days=n_days)
        return Period(min(other, pov), max(other, pov))


def read_packs():
    packs_purchased = {}
    DT_FMT = "%Y-%m-%d"
    with open("../practiceData/Practise_PackPurchase.csv", "r") as packs_file:
        _ = next(packs_file)
        for line in packs_file:
            record = line.strip().split(",")

            msisdn = record[0]
            purchase_date = datetime.strptime(record[1], DT_FMT)
            pack_amount = float(record[2])

            if msisdn not in packs_purchased:
                packs_purchased[msisdn] = Purchases()

            packs_purchased[msisdn].add(purchase_date, pack_amount)

    return packs_purchased


def is_upsell(purchases, context_date):
    prior_period = Period.from_pov(context_date, -30)
    post_period = Period.from_pov(context_date, 29)

    prior_max = purchases.get_max_value_between(prior_period)
    post_max = purchases.get_max_value_between(post_period)

    return post_max >= 1.1 * prior_max


def write_labels(packs_purchased):
    window = Period(datetime(2025, 7, 2), datetime(2025, 5, 1))
    context_window = list(window.make_range())

    with open("./upgradeLabel.csv", "w") as label_file:
        print("msisdn,context_date,label", file=label_file)

        for msisdn, purchases in packs_purchased.items():
            for context_date in context_window:
                label = 1 if is_upsell(purchases, context_date) else 0
                print(f"{msisdn},{context_date.date()},{label}", file=label_file)


if __name__ == "__main__":
    write_labels(read_packs())
