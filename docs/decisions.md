# Decisions

Newest first. Add a line when you decide something the next person would otherwise ask about.

### 2026-12-25 · First version

- **One table and one set of screens for dukans and farms.** They work the same way with the direction of money turned round. Two copies would drift apart.
- **The due is worked out, never stored.** A stored due goes wrong the first time an old entry is edited.
- **"Dark egg" in the first brief was read as duck egg** (হাঁসের ডিম). Hen is chosen by default.
- **One egg type per entry.** Two types on a day are two entries, and the WhatsApp message covers the whole day in one.
- **Entries can be edited and deleted.** Mistakes happen at a busy counter. A deletion asks first.
- **Importing merges; there is no "replace all".** An owner restoring the wrong file must not lose today's work.
- **The scheduler runs while the app is open**, not in the background. Books change only while the app is open, and Android limits background work. `workmanager` can be added if this proves too little.
- **Google permission is `drive.file` only.** The app sees nothing else in the owner's Drive, and Google asks for no review.
- **No sign-in.** One owner, one phone. The template's login, profile and onboarding screens were removed; its network layer stays for a future server.
- **Android first.** iOS builds from the same code but has not been run. Web is for a quick look and for tests.
- **Bangla by default**, digits included; English in settings. Arabic from the template was removed.
