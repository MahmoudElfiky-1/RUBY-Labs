# Ruby Lab: AI + Human Handshake

> **Duration:** 3 hours | **Level:** Beginner–Intermediate Ruby
>
> **Objective:** Experience the full spectrum of Ruby development — writing it solo, debugging AI-generated code, and building a real tool by collaborating with AI.

---

## Prerequisites

Before the session starts, make sure you have ruby installed on your machine by using `asdf`.

## Schedule

| Time          | Duration | Phase                                  |
| ------------- | -------- | -------------------------------------- |
| 13:00 – 13:45 | 45 min   | Phase 1: Pure Human — Grade Calculator |
| 13:45 – 14:30 | 45 min   | Phase 2: The AI Audit — Bank Account   |
| 14:30 – 14:45 | 15 min   | Break                                  |
| 14:45 – 15:45 | 60 min   | Phase 3: Vibe Code — Password Vault    |
| 15:45 – 16:00 | 15 min   | Show & Tell                            |

---

## Phase 1 — Pure Human: Grade Calculator

**Time:** 13:00 – 13:45 (45 minutes)

### Rules

- **No AI.** No ChatGPT, no Copilot, no suggestions.
- You may use [ruby-doc.org](https://ruby-doc.org) for syntax lookups only.
- Work individually.

### Task

Build a command-line Grade Calculator in Ruby. The program should:

1. Ask the user how many scores they want to enter.
2. Collect each score as input (numbers between 0 and 100).
3. Calculate and display:
   - The **average** score
   - The **letter grade** based on the average
   - The **highest** and **lowest** scores

### Grading Scale

| Average  | Letter Grade |
| -------- | ------------ |
| 90 – 100 | A            |
| 80 – 89  | B            |
| 70 – 79  | C            |
| 60 – 69  | D            |
| Below 60 | F            |

### Expected Terminal Output

```
How many scores? 4
Enter score 1: 88
Enter score 2: 72
Enter score 3: 95
Enter score 4: 60

Results:
  Average : 78.75
  Grade   : C
  Highest : 95
  Lowest  : 60
```

> **Need a hint?** Run `ruby lab_hints_exe.rb` in your terminal.

---

## Phase 2 — The AI Audit: Bank Account Bug Hunt

**Time:** 13:45 – 14:30 (45 minutes)

### Background

A developer used AI to generate a `BankAccount` class in Ruby. The AI made **5 mistakes** — 2 syntax errors and 3 logic flaws. Your job is to find and fix all 5.

### Task

1. Open the file `bank_account_buggy.rb`.
2. Read through the code carefully.
3. For each bug you find, add a comment above the line in this format:

```ruby
# BUG [number]: [what is wrong] → FIX: [what it should be]
```

4. Fix the code so that it runs correctly.
5. Test it by running `ruby bank_account_buggy.rb` — it should produce sensible output with no errors.

### What to Look For

There are exactly:

- **2 syntax errors** — Ruby will refuse to run the file at all until these are fixed.
- **3 logic flaws** — Ruby will run but produce wrong results (wrong numbers, or no protection against bad states).

### Answer Checklist (fill in after you find each one)

| #   | Type   | Line (approx.) | Description |
| --- | ------ | -------------- | ----------- |
| 1   | Syntax |                |             |
| 2   | Syntax |                |             |
| 3   | Logic  |                |             |
| 4   | Logic  |                |             |
| 5   | Logic  |                |             |

### Expected Correct Output (after all fixes)

```
=== Account Info ===
Owner  : Alice
Balance: $1000.00

Depositing $500...
  New balance: $1500.00

Withdrawing $200...
  New balance: $1300.00

Applying 5% interest...
  New balance: $1365.00

Attempting to overdraw $2000...
  Error: Insufficient funds. Balance: $1365.00
```

---

## Break

**14:30 – 14:45** — Step away from the screen, get some water.

---

## Phase 3 — Vibe Code: Password Vault

**Time:** 14:45 – 15:45 (60 minutes)

### Concept

"Vibe coding" means you direct AI to write code, you review it, understand it, and assemble the final product. **You are the architect. AI is your intern.**

### Task

Build a personal **command-line Password Vault** in Ruby. When it is done, you can actually use it to store your own passwords.

### Requirements

#### Core (must complete all of these)

- [ ] A `PasswordVault` class that is the heart of the app
- [ ] On startup, ask for a **master password** — if it is wrong, exit immediately
- [ ] A **terminal menu loop** with these options:

```
=== Password Vault ===
1. Add entry
2. List services
3. Get entry
4. Delete entry
5. Exit
```

- [ ] `add_entry` — prompts for service name, username, and password, then saves the entry
- [ ] `list_services` — prints all saved service names
- [ ] `get_entry` — prompts for a service name and displays the username + password
- [ ] `delete_entry` — prompts for a service name and removes it
- [ ] **Persistence** — save all entries to a SQLite database (`vault.db`) using the `sqlite3` gem. Entries must survive between runs.
- [ ] **Encryption** — stored passwords must be AES-256 encrypted using Ruby's built-in `openssl` library. The master password is the encryption key. Plain text passwords must **never** appear in `vault.db`.

#### Challenge — Forgot the Master Password?

> Think about this before coding: if the master password is the encryption key, and the user forgets it, **all their vault data is unrecoverable** — by design. But real apps solve this. How would you?

Pick one recovery strategy and implement it:

| Strategy                | How it works                                                                                                                                                                                               |
| ----------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Recovery key**        | On first setup, generate a random one-time recovery code. Print it once and tell the user to save it. Store a hashed version. If they forget the master password, they enter the recovery key to reset it. |
| **Security question**   | Ask the user a secret question on setup (e.g. "First pet's name?"). Store the answer as a bcrypt hash. Use it as a fallback to reset the master password.                                                  |
| **Export before reset** | Do not allow recovery — but add a `6. Export & Reset` menu option that decrypts and exports all entries to a plain text file before wiping the database.                                                   |

You only need to implement **one** of these. Discuss with your neighbour which trade-offs each approach has.

#### Bonus (if you finish early)

- [ ] Generate an `index.html` file from your vault data
  - Show service names and usernames only — **never expose passwords in HTML**
  - Style it with CSS: dark background, card layout, clean font
  - Open `index.html` in a browser — it should work as a personal dashboard

### File Structure

```
ITI/
├── password_vault.rb     ← your main script
├── vault.db              ← SQLite database, auto-created on first run
└── index.html            ← bonus: generated by your script
```

### Setup — Install the gem first

Before writing any code, run this in your terminal:

```bash
gem install sqlite3
```

> `openssl` is already included in Ruby's standard library — no extra install needed.

### Suggested AI Prompts (use these as starting points, then modify)

**To get started:**

> "Write a Ruby CLI password vault app using the sqlite3 gem. It should ask for a master password on startup. Then show a menu: add entry, list services, get entry, delete entry, exit. Store all entries in a SQLite database called vault.db with a table named entries (id, service, username, password). Encrypt stored passwords using AES-256-CBC from Ruby's openssl library, with the master password as the key."

**To add the forgot-password challenge:**

> "Add a recovery key feature to my Ruby password vault. On first run, generate a random 24-character recovery code, print it once to the terminal, and store a SHA-256 hash of it in the database. If the user runs the app with `--recover`, prompt for the recovery code, verify the hash, and allow them to set a new master password."

**To add the bonus:**

> "Add a method to my PasswordVault class that queries the SQLite database and generates an index.html file showing all service names and usernames in a dark-themed card layout. Do not include passwords in the HTML."

**To improve it:**

> "Add input validation so the user cannot add an entry with a blank service name or password."

> **Need a hint?** Run `ruby lab_hints_exe.rb` in your terminal.

### Flow Diagram

```
ruby password_vault.rb
        ↓
  Ask master password
        ↓
  ┌─────────────────────┐
  │     Main Menu       │
  ├─────────────────────┤
  │ 1 → Add entry       │──→ prompt service/username/password → encrypt → INSERT into vault.db
  │ 2 → List services   │──→ SELECT service FROM entries
  │ 3 → Get entry       │──→ prompt service name → SELECT → decrypt → display
  │ 4 → Delete entry    │──→ prompt service name → DELETE FROM entries
  │ 5 → Exit            │──→ quit
  └─────────────────────┘
```

---

## Show & Tell

**Time:** 15:45 – 16:00

Each student picks **one Ruby trick** they used today and explains it to the group in 1–2 minutes.

### Prompt ideas (pick one or share your own)

- Show a one-liner using `.select`, `.map`, or `.reject` from your code
- Explain what `attr_reader` / `attr_accessor` does and where you used it
- Show how `gets.chomp` works and why `.chomp` matters
- Explain the difference between `puts` and `print`
- Show how you used string interpolation `"#{...}"` — and where it can go wrong (hint: Phase 2)
- Explain what a SQL `SELECT` query returns in Ruby and how you accessed the columns
- Show how AES encryption works: why do you need an IV, and why is it safe to store it alongside the ciphertext?
- Discuss: if someone copies your `vault.db` file, can they read your passwords? Why or why not?
- Show your bonus HTML generation method if you built it

---

## Submission

At the end of the session, make sure you have:

- [ ] `grade_calculator.rb` — Phase 1
- [ ] `bank_account_buggy.rb` — Phase 2 (with bug comments and fixes applied)
- [ ] `password_vault.rb` — Phase 3
- [ ] `vault.db` — SQLite database generated by your vault app
- [ ] `index.html` _(bonus)_

---

_Good luck — and remember: understanding the code matters more than the number of lines you write._
