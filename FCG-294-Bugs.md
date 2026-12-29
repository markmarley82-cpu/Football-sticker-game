# FCG League · Market bug report
29 December 2026 · Studio save 294, GitHub main bbd5e9fb8b22957609850c5996425354669a2c90

Reproduced using the repository's Luau server tests with mock profiles. No live accounts, real currency or persistent data were used. These tests cover the public Market board, separate from the direct trade desk.

## 1. Selling spares can sell the only plain copy reserved for an offer
**Priority: high.** The seller receives coins, but loses the card they listed. Accepting the stale offer fails. The recipient can be blocked from receiving a replacement request.

1. Give A three copies of one five-star card, two shiny and one plain. Give B two plain copies of another same-tier card.
2. A and B each list a card. A sends B a swap request.
3. A presses Sell All. The same problem occurs with Sell 1.
4. A gets 150 coins. Both shiny cards remain, but the listed plain copy is gone. A still sees their own listing and B still sees it on the board.
5. B tries to accept and receives “Offer changed. Refresh the board.” Player C has a valid matching spare and gets “Request unavailable. Refresh the board.” Withdrawing and reposting B's offer lets C send a request.

Controls with three copies and either zero or one shiny allowed a sale and a subsequent valid request. No invalid transfer completed.

**Where to look:** src/StickerServer.lua lines 3460–3471, 3917–3924, 3991–4007 and 4019–4024. The sale guard checks total copies but overlooks how many plain copies are left. The direct trade logic in src/TradeServer.lua lines 118–128 already distinguishes those counts.

**Regression target:** Reserve one plain copy while listed. Check Sell 1 and Sell All with one, two and three plain copies and extra shinies. A failed acceptance must not strand the recipient's pending request.

## 2. A listed prospect stays on the board after entering the starting XI
**Priority: medium.** A prospect in the team cannot be traded, but other managers still see the offer.

1. List a single unselected prospect. Put that prospect into slot 11 and save the team.
2. Refresh both Market views. Both still show the listing.
3. Withdraw and try to list that same prospect again. The server correctly refuses.

**Where to look:** src/StickerServer.lua lines 1936–1961, 3460–3471 and 4019–4024. When a lineup changes, recheck the listed player, clear any invalid offer and associated requests, and refresh both sides.

**Regression target:** Check manual selection and auto-pick, then remove the player from the XI and verify a fresh offer works.

## Public build comparison

Both Market reproductions and the three-player blocked request produced identical output on the scripts at 47241bb5 (reported published version 292) and bbd5e9fb (saved version 294). No production playtest was performed.

## 3. Minor wording issue while saving a design

Press Apply Design with one second left on the cooldown. The UI says “1 seconds”. The draft remains available, which is correct. See src/StickerServer.lua line 3611 and logs/phonechecks. Use singular when the rounded count is one.

## Coverage at report time

All 41 game scripts compiled. All 38 suites enumerated by tests/check.sh passed, as did cup.lua and tradeview.lua. The tests were run individually using the repository bundler. The long runtime and packtiers suites finished after removing an initial 90-second timeout. The optional matchmovement suite was still running at the report cutoff and is excluded from the pass total. The old-save test used the 292 source directory instead of a local git archive, three seeds and eight managers per seed. Round trips from 292 through 294 and back passed. Tests and logs use simulated players only.
