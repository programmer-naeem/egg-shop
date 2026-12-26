# The words of this business

Use these words in code, screens and talk. One idea, one word.

| Word | In Bangla | Means |
|---|---|---|
| Party | — | Anyone the shop trades with: a dukan or a farm. Code only; the user never sees this word. |
| Dukan | দোকান | A small shop that buys eggs from us. It owes us. |
| Farm | খামার | Where we buy eggs. We owe it. |
| Trade | ডিম বিক্রি / ডিম কেনা | Eggs that changed hands: a sale to a dukan, a purchase from a farm. |
| Payment | টাকা নিন / টাকা দিন | Money that changed hands without eggs. |
| Entry | লেনদেন | A trade or a payment: one line in an account. |
| Ledger | সব লেনদেন | One party's whole account, with a running due. |
| Due | বাকি | What is still to be paid. For a dukan it is ours to collect, for a farm ours to pay. |
| Opening due | আগের বাকি / শুরুর বাকি | What was due before the party was added to the app. |
| Advance | অগ্রিম জমা | Paid more than was due: a due below zero. |
| Statement | হিসাব | One party's day, as it is sent on WhatsApp. |
| Day book | আজকের হিসাব | One day, with every party. |

## Rules of the business

- `due = opening due + price of all trades − all money paid`. The due is never stored.
- A trade can be paid in full, in part, not at all, or with extra toward an old due.
- Egg types: hen (মুরগি), duck (হাঁস), other (অন্যান্য). Price is for one egg.
- Money is counted in whole paisa, never in a `double`.
- An entry belongs to a business day, which the user can set to an earlier date.
