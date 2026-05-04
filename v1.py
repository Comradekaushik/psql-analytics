from datetime import datetime, timedelta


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

            if (
                msisdn not in packs_purchased
                or purchase_date not in packs_purchased[msisdn]
            ):
                packs_purchased[msisdn][purchase_date] = pack_amount
            elif packs_purchased[msisdn][purchase_date] < pack_amount:
                packs_purchased[msisdn][purchase_date] = pack_amount

    return packs_purchased


def write_labels(packs_purchased):
    context_window = datetime(2025, 5, 1), datetime(2025, 7, 2)
    lookback = timedelta(30)
    lookforward = timedelta(29)

    with open("./upgradeLabel.csv", "w") as label_file:
        print("msisdn,context_date,label", file=label_file)

        for msisdn in packs_purchased:
            context_date = context_window[0]
            while context_date <= context_window[1]:
                max_purchase_window1 = 0
                max_purchase_window2 = 0
                window1_start = context_date - lookback
                window2_end = context_date + lookforward

                max_purchase_window1 = max(
                    v
                    for k, v in packs_purchased[msisdn]
                    if k >= window1_start and k < context_date
                )
                max_purchase_window2 = max(
                    v
                    for k, v in packs_purchased[msisdn]
                    if k < window2_end and k >= context_date
                )

                label = 1 if max_purchase_window2 >= 1.1 * max_purchase_window1 else 0

                print(f"{msisdn},{context_date.date()},{label}", file=label_file)


if __name__ == "__main__":
    write_labels(read_packs())
    print(datetime.now())