# JustNumbers product direction

> This is the broader product brief. See IMPLEMENTATION_PLAN.md and VERIFICATION.md for the current, verified build and its explicit limitations.

I want to build a privacy-first personal finance tracker. The application must work completely offline and must not require an account, email address, phone number, cloud service, bank connection, or internet access.

The product should behave like a private ledger and calculator. It should show financial facts without judging the user, scoring their behaviour, comparing them with others, selling financial products, or using guilt-based messaging.

## Product objective

Build a personal finance application that allows users to:

* Record income, expenses, and transfers.
* Create predefined and custom categories.
* Manage multiple financial accounts.
* Create recurring income and expenses.
* Track loans and EMIs.
* Calculate EMI from principal, interest rate, and duration.
* Estimate interest rate from principal, duration, and EMI.
* View factual reports and summaries.
* Receive configurable local reminders.
* Back up and restore their data.
* Later synchronize directly between their own devices without a cloud server.

The first release should be a desktop application, initially optimized for Windows. The architecture should remain portable to Android and iOS.

## Core product principles

### Privacy by design

The application must:

* Work without internet access.
* Store all financial data locally.
* Contain no advertisements.
* Contain no analytics SDKs.
* Contain no behavioural tracking.
* Contain no remote crash-reporting service.
* Contain no loan, credit-card, insurance, or investment promotions.
* Never upload financial data.
* Never access contacts, messages, photos, call logs, location, bank accounts, browser history, clipboard history, or unrelated files.
* Request only permissions needed for notifications, user-selected files, local networking, Bluetooth, or nearby-device synchronization.
* Clearly explain every requested permission.
* Allow users to inspect the local database and backup location.
* Allow complete export and permanent deletion of data.

Do not add telemetry unless the user explicitly opts in. The default must be no telemetry.

### Neutral financial language

Do not use language such as:

* Bad spending
* Poor financial health
* Irresponsible
* You failed
* You overspent
* Unhealthy habit
* Financial score
* Better than other users

Use factual language such as:

* Expenses this month: ₹42,500
* Income this month: ₹58,000
* Difference: ₹15,500
* EMI due on August 5
* Grocery expenses increased by ₹1,200 compared with last month

Do not use motivational streaks, confetti, shame, guilt, warnings about ordinary spending, or comparisons with other users.

Red should be reserved for errors, invalid data, overdue obligations, or destructive actions. Normal expenses should not automatically be presented as negative behaviour.

## Recommended technology direction

Prefer:

* Flutter and Dart for a shared desktop and future mobile codebase.
* SQLite for local structured storage.
* Drift or an equivalent strongly typed SQLite abstraction.
* A SQLCipher-compatible database encryption solution where practical.
* Local operating-system notifications.
* A clean separation between UI, domain logic, persistence, reminder scheduling, backup, and future synchronization.

Do not hard-code the architecture around a cloud backend.

Before adopting any package, verify that it supports the intended desktop and mobile platforms and is actively maintained.

## Application structure

Use a modular architecture with at least these layers:

1. Presentation layer
2. Application or use-case layer
3. Domain layer
4. Persistence layer
5. Notification service
6. Backup and restore service
7. Loan calculation engine
8. Reporting engine
9. Future synchronization engine
10. Security and encryption service

Financial calculations must not be embedded directly in UI components.

## Main navigation

Use the following primary navigation:

* Home
* Transactions
* Recurring
* Loans
* Reports
* Accounts
* Settings

The interface should be simple, calm, readable, and suitable for regular daily use.

## Accounts

Users must be able to create accounts such as:

* Cash
* Bank account
* Savings account
* Current account
* Credit card
* Digital wallet
* Business account
* Investment account
* Custom account

Each account should contain:

* Unique ID
* Name
* Account type
* Opening balance
* Currency
* Optional description
* Include or exclude from overall balance
* Active or archived status
* Created timestamp
* Modified timestamp

Do not support automatic bank synchronization.

For the initial release, support one primary currency per user profile. Keep the data model ready for future multi-currency support.

## Transactions

Support three primary transaction types:

1. Income
2. Expense
3. Transfer

Transfers between the user’s own accounts must not be counted as income or expenses.

Each transaction should support:

* Unique ID
* Transaction type
* Date
* Optional time
* Amount
* Account
* Destination account for transfers
* Category
* Optional subcategory
* Description
* Optional notes
* Optional tags
* Status
* Recurring-series reference
* Loan-payment reference
* Created timestamp
* Modified timestamp
* Created-by-device identifier
* Modified-by-device identifier
* Revision number
* Archived or deleted timestamp

Transaction statuses should include:

* Planned
* Due
* Pending
* Cleared
* Paid
* Skipped
* Cancelled

Support editing and deleting transactions. Prefer soft deletion so future synchronization can propagate deletions.

Support split transactions. A single payment may be divided across multiple categories while preserving the original total.

Validate that the split total equals the transaction total.

## Income categories

Provide editable defaults including:

* Salary
* Business income
* Rent received
* Interest
* Dividend
* Pension
* Refund
* Gift
* Sale of asset
* Freelance income
* Commission
* Custom

Users must be able to:

* Create categories
* Rename categories
* Reorder categories
* Hide categories
* Archive categories
* Create subcategories

Do not permanently delete a category that is referenced by existing transactions. Archive it instead.

## Expense categories

Provide editable defaults including:

* Groceries
* Food and dining
* Housing
* Rent
* Utilities
* Electricity
* Water
* Internet
* Mobile
* Transport
* Fuel
* Vehicle maintenance
* Healthcare
* Medicines
* Education
* Insurance
* Loan repayment
* Credit-card payment
* Entertainment
* Shopping
* Taxes
* Business expenses
* Family support
* Repairs and maintenance
* Travel
* Subscriptions
* Personal care
* Custom

## Recurring transactions

Recurring items must be stored as templates.

Do not silently mark a recurring income or expense as completed.

When an occurrence becomes due, create or display it as a pending occurrence that the user can:

* Confirm
* Edit
* Mark as paid
* Mark as received
* Skip
* Reschedule
* Cancel

Support recurrence patterns including:

* Daily
* Weekly
* Monthly
* Yearly
* Every selected number of days
* Every selected number of weeks
* Every selected number of months
* Specific weekday
* Specific day of month
* Last day of month
* Fixed number of occurrences
* Until a selected date
* Until manually stopped

When editing a recurring item, provide:

* Edit only this occurrence
* Edit this and future occurrences
* Edit the complete series

Recurring templates should support:

* Start date
* Optional end date
* Number of occurrences
* Next due date
* Account
* Category
* Amount
* Reminder settings
* Auto-create pending occurrence
* Active, paused, completed, or cancelled status

## Loans and EMI tracking

Allow the user to create loans with:

* Loan name
* Lender name
* Principal
* Start date
* Annual interest rate
* Duration
* Number of instalments
* EMI amount
* EMI due day
* Interest method
* Processing fee
* Insurance or other charges
* Current outstanding balance
* Optional notes

Support at least:

* Reducing-balance interest
* Flat-rate interest
* Fixed interest rate

Clearly distinguish flat-rate interest from reducing-balance interest.

For reducing-balance loans, use the standard EMI formula:

EMI = P × r × (1 + r)^n / ((1 + r)^n - 1)

Where:

* P is principal.
* r is the monthly interest rate.
* n is the total number of monthly instalments.

Support these calculator modes:

1. Calculate EMI from principal, annual interest rate, and duration.
2. Calculate duration from principal, annual interest rate, and EMI.
3. Estimate annual interest rate from principal, EMI, and duration.
4. Calculate total interest and total repayment.

Use a numerical solver such as binary search or Newton-Raphson for reverse interest-rate estimation.

Label reverse-calculated rates as estimates because lender rounding, processing fees, insurance, irregular payment dates, and other charges may affect the effective rate.

Generate an amortization schedule containing:

* Instalment number
* Due date
* Opening principal
* EMI
* Principal component
* Interest component
* Additional payment
* Closing principal
* Payment status

Support loan payment statuses:

* Upcoming
* Due
* Paid
* Partially paid
* Missed
* Skipped
* Rescheduled

Future-ready architecture should allow:

* Part-prepayments
* Rate changes
* EMI changes
* Missed-payment charges
* Foreclosure
* Loan restructuring

These advanced features do not need to be included in the first MVP unless required for the core calculation model.

## Dashboard

The Home screen should show:

* Combined included-account balance
* Income this month
* Expenses this month
* Difference between income and expenses
* Upcoming recurring entries
* Upcoming EMIs
* Recent transactions
* Account balances
* Optional simple monthly trend

Do not add financial scores or unsolicited advice.

Allow users to hide dashboard sections.

## Reports

Provide factual reports including:

* Monthly income and expenses
* Cash-flow difference
* Expenses by category
* Income by source
* Account balances
* Account history
* Loan repayment progress
* Principal versus interest
* Upcoming obligations
* Recurring transaction summary

Reports should support:

* Date-range selection
* Account filtering
* Category filtering
* Transaction-type filtering
* Export to CSV
* Export to printable format later

Do not interpret the reports emotionally.

## Reminders

Support local notifications for:

* Daily transaction-entry reminder
* Upcoming recurring income
* Upcoming recurring expenses
* EMI due dates
* Overdue pending entries
* Backup reminder

The daily reminder should allow:

* User-defined time
* Selected weekdays
* Only remind if no entries were recorded that day
* Snooze
* Skip today
* Pause reminders
* Disable reminders

Use neutral notification wording.

Example:

“No transactions have been recorded today. Open the app to add one, or dismiss this reminder.”

Do not claim that an item is paid or received until the user confirms it.

## Backup and restore

Backup is a core feature.

Provide:

* Manual full backup
* Encrypted backup
* Restore from backup
* Automatic backup to a user-selected local folder
* Configurable backup frequency
* Backup history
* Last successful backup date
* Database integrity validation
* CSV export
* Structured JSON export

The backup format should be documented and versioned.

Restoring a backup should:

* Validate the file
* Show backup date and basic metadata
* Warn before replacing data
* Optionally create a safety backup before restore
* Handle schema migrations
* Clearly report errors

Never upload backups automatically.

## Security

Provide an optional application lock using:

* PIN
* Password
* Operating-system biometric support where available later

Store secrets using operating-system secure storage where possible.

Encrypt sensitive local data where practical.

Do not invent a custom cryptographic algorithm.

Use established authenticated encryption and key-derivation standards.

Do not store the encryption password in plain text.

## Future direct device synchronization

Design the data model now so direct device-to-device synchronization can be added later.

Every syncable record should contain:

* Stable globally unique ID
* Created timestamp
* Modified timestamp
* Originating device ID
* Last modifying device ID
* Revision number
* Deleted timestamp
* Sync metadata

The future sync system must support:

* Same Wi-Fi network
* Personal hotspot or PAN
* Direct local connection
* Bluetooth-assisted discovery
* Encrypted sync files transferred by USB cable, pen drive, or manually selected folder
* No central cloud server
* No account
* No phone number
* No email address

Do not implement cloud synchronization as a hidden dependency.

## Accessibility and usability

The app should support:

* Keyboard navigation
* Clear focus states
* High text contrast
* Scalable text
* Screen-reader labels
* Consistent date and currency formatting
* Confirmation for destructive actions
* Undo where practical
* Search and filtering
* Empty-state guidance
* Clear validation messages

Avoid overly dense dashboards and decorative animation.

## Testing requirements

Add automated tests for:

* Transaction calculations
* Transfers
* Split transactions
* Category totals
* Recurring-date generation
* Month-end recurrence
* Leap years
* EMI calculations
* Reverse interest estimation
* Amortization schedules
* Rounding
* Early and additional payments
* Backup creation
* Backup validation
* Restore
* Database migrations
* Soft deletion
* Reports
* Input validation

Use deterministic test data.

Provide a development-only sample-data generator that can create realistic accounts, transactions, recurring items, and loans. It must not be included or exposed in production builds.

## Data precision

Do not store monetary values using floating-point numbers.

Store money using integer minor units, such as paise for INR, or use an exact decimal representation.

Clearly define rounding rules for EMI calculations, reports, account balances, and split transactions.

## Error handling

The application must:

* Never silently discard financial data.
* Never overwrite a database without confirmation.
* Handle interrupted writes safely.
* Use database transactions for multi-record operations.
* Display actionable errors.
* Log technical errors locally without including unnecessary financial details.
* Allow local logs to be reviewed and deleted by the user.

## Out of scope for the initial release

Do not implement:

* Bank-account linking
* SMS reading
* Email reading
* Credit-score integration
* Loan recommendations
* Financial product advertisements
* AI financial advice
* Cloud accounts
* Cloud synchronization
* Investment market prices
* Cryptocurrency prices
* Receipt OCR
* Shared family accounts
* Multi-user collaboration
* Gamification
* Social comparisons

## Expected deliverables

Before implementation, produce:

1. Proposed architecture
2. Folder structure
3. Database schema
4. Entity relationships
5. Main user flows
6. Screen list
7. State-management approach
8. Encryption approach
9. Backup format
10. Calculation specifications
11. Testing strategy
12. Implementation phases

Then begin implementation in small, testable stages.

Do not implement all features in one large pass. Keep the application runnable after every phase.
