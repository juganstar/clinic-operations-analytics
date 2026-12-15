# Business analysis findings — 04–06

Source: exported PostgreSQL query results, retained in `data/processed/`. All data are synthetic.

## 04 — Clinic performance

- Central Medical has the highest no-show rate (566 / 2,900 = 19.52%) and potential lost revenue (EUR 31,070).
- Horizon Clinic has the lowest no-show rate (247 / 3,096 = 7.98%).
- Central Medical has the highest recorded reminder coverage (81.45%). Reminder failure rates across clinics range from 7.89% to 8.76%.
- Reconciled totals: 15,000 appointments, 2,002 no-shows and EUR 111,675 in potential lost revenue.

## 05 — Central Medical deep dive

- Among 2,362 reminder attempts, 1,797 were recorded as delivered, 207 failed and 358 were sent without confirmed delivery.
- No invalid attempt timing was found under the tested rule (missing attempt timestamp, attempt before booking, or attempt at/after the scheduled appointment).
- Among appointments with delivered status, 305 / 1,797 (16.97%) were no-shows, representing EUR 17,145 in potential lost revenue.
- General Medicine has the highest no-show rate in this subset (18.46%); Dentistry has the highest potential lost revenue (EUR 5,040).
- Rates range from 15.43% to 18.46% across the five specialties. This is descriptive, not a significance test.
- Price is fixed by specialty in the synthetic data; their effects cannot be separated here.

## 06 — Reminder channel performance

| Channel | Central Medical no-show rate, delivered | Other clinics no-show rate, delivered | Gap (percentage points) |
| --- | ---: | ---: | ---: |
| SMS | 18.43% | 9.47% | 8.96 |
| WhatsApp | 17.02% | 10.42% | 6.60 |
| Email | 15.37% | 9.29% | 6.08 |

- Central Medical has a higher observed no-show rate after recorded delivery across all three channels.
- Aggregate rates: Central Medical 305 / 1,797 = 16.97%; other clinics 724 / 7,450 = 9.72%.
- WhatsApp has the highest recorded failure rate at Central Medical (9.29%), while SMS has the highest no-show rate among recorded deliveries (18.43%).
- The six rows reconcile to 12,000 reminder attempts, 9,247 deliveries, 992 failures, 1,761 unconfirmed deliveries, and 1,029 no-shows among recorded deliveries.
- No evidence here establishes that changing the channel would reduce no-shows. Investigate appointment timing, lead time and case mix before recommending a channel change.

## Interpretation and limitations

- No-show rates use all recorded appointments in each relevant group as the denominator, including cancellations and reschedules. An attendance-eligible denominator should be separately defined and evaluated.
- Recorded delivery is not independently verified delivery or message readership. No delivery timestamp or external provider logs are available in these extracts.
- Fee sums represent potential lost gross revenue, not profit or guaranteed recoverable income.
- The synthetic generator deliberately varies no-show risk by clinic and reminder-related factors. These observations demonstrate the analytical workflow, not real-world clinic performance or causal effects.
- Next: data quality checks, followed by an interactive Power BI model for additional segmentation.
