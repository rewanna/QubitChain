# QubitChain

## Overview

**QubitChain** is a decentralized **Quantum Computing Power Marketplace** built on the Stacks blockchain. It allows quantum computing providers to list their processing capacity, and users to book, fund, and execute quantum tasks securely through smart contracts. QubitChain introduces transparency, automation, and dynamic pricing into the emerging field of distributed quantum computation.

---

## Key Features

### 1. Resource Listing

* Quantum computing suppliers can **list their resources** by specifying:

  * `processing-capacity` (computational units offered)
  * `price-per-unit` (cost in STX per capacity unit)
* Each listing is automatically assigned a unique `listing-id` and set to active status.

### 2. Dynamic Market Operations

* The marketplace uses a **dynamic multiplier (`market-multiplier`)** to adjust prices according to demand.
* Admins can periodically update the multiplier to simulate market elasticity.

### 3. Booking Quantum Resources

* Users can **book computing resources** from suppliers by paying the appropriate amount in STX.
* The contract automatically transfers STX from the user’s balance to the supplier’s.
* Ensures resource availability and sufficient user balance before executing a booking.

### 4. Job Submission and Tracking

* Users can **submit computational jobs** tied to a booked resource.
* Each job is placed into a “queued” state by default.
* An authorized off-chain oracle (contract owner) can update the job’s status to “processing,” “completed,” or other states.

### 5. Account Funding and Withdrawals

* Users can **add funds** to their account within the contract for faster bookings.
* Withdrawals are processed securely via STX transfers from the contract to the user.
* Balance checks prevent overdrafts or double withdrawals.

### 6. Oracle Integration

* Two oracle-accessible functions enhance contract flexibility:

  * **`set-job-status`**: Updates computational job states.
  * **`adjust-demand-factor`**: Modifies market pricing dynamics based on real-world demand.

---

## Core Data Structures

| Map / Variable        | Description                                                      |
| --------------------- | ---------------------------------------------------------------- |
| `computing-resources` | Stores listings for each supplier’s quantum computing offerings. |
| `account-balances`    | Tracks the STX balance of every registered participant.          |
| `next-listing-id`     | Keeps count of the next listing to assign unique IDs.            |
| `task-state`          | Stores the current global job processing status.                 |
| `market-multiplier`   | A dynamic factor adjusting pricing to reflect demand changes.    |
| `cumulative-value`    | Tracks the aggregate total value of all listings in the market.  |

---

## Public Functions

| Function                                                  | Description                                                      |
| --------------------------------------------------------- | ---------------------------------------------------------------- |
| **`create-listing(processing-capacity, price-per-unit)`** | Registers a new computing resource for sale.                     |
| **`toggle-availability(listing-id, is-active)`**          | Enables or disables a listing.                                   |
| **`book-resource(supplier, listing-id, amount)`**         | Books an active listing and transfers payment.                   |
| **`add-funds(amount)`**                                   | Deposits STX into the user’s internal balance.                   |
| **`remove-funds(amount)`**                                | Withdraws STX from the user’s balance.                           |
| **`submit-job(supplier, listing-id, task-data)`**         | Submits a computational job tied to a booking.                   |
| **`set-job-status(new-status)`**                          | Updates a job’s current status (admin-only).                     |
| **`adjust-demand-factor(new-multiplier)`**                | Adjusts market pricing through a demand multiplier (admin-only). |

---

## Read-Only Functions

| Function                                            | Description                                                  |
| --------------------------------------------------- | ------------------------------------------------------------ |
| **`fetch-job-status()`**                            | Returns the current global job state.                        |
| **`calculate-dynamic-price(supplier, listing-id)`** | Computes current price using the active multiplier.          |
| **`get-balance(account)`**                          | Returns a user’s account balance.                            |
| **`get-listing-info(supplier, listing-id)`**        | Retrieves detailed info about a supplier’s resource listing. |
| **`get-total-market-value()`**                      | Returns the cumulative market value of all listed resources. |

---

## Error Handling

| Constant                   | Code | Description                                   |
| -------------------------- | ---- | --------------------------------------------- |
| `err-unauthorized`         | 100  | Action not permitted for non-admins.          |
| `err-not-found`            | 101  | Resource or listing not found.                |
| `err-already-exists`       | 102  | Attempted to create a duplicate record.       |
| `err-insufficient-balance` | 103  | User lacks enough balance to book a resource. |
| `err-insufficient-funds`   | 104  | User’s withdrawal exceeds available balance.  |
| `err-invalid-input`        | 105  | Invalid data provided for processing.         |

---

## Example Workflow

1. **Supplier Registration**
   A quantum computing provider creates a listing for their available compute units.

2. **User Deposit**
   A user funds their account using the `add-funds` function.

3. **Resource Booking**
   The user books compute time through `book-resource`, transferring payment automatically.

4. **Job Submission**
   The user submits a quantum task via `submit-job` and awaits processing.

5. **Status Update**
   The oracle updates job progress using `set-job-status`.

6. **Earnings Withdrawal**
   The supplier withdraws accumulated funds from completed bookings.

---

## Security and Access Control

* **Admin Privileges**: Only the contract owner can modify market parameters or update job states.
* **Balance Protection**: Ensures users cannot spend or withdraw more than their account balance.
* **Input Validation**: Blocks zero-value and invalid input operations.
* **Transparent Execution**: All listings, payments, and job updates are publicly auditable on-chain.

---

## Design Principles

* **Transparency**: Each listing and transaction is immutable and verifiable.
* **Automation**: Payment and job queuing are self-executing without intermediaries.
* **Scalability**: Supports dynamic pricing and multiple active listings.
* **Security**: Role-based restrictions ensure trusted marketplace operation.
