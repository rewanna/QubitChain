;; Quantum Computing Power Marketplace
;; Define constants
(define-constant owner tx-sender)
(define-constant err-not-auth (err u100))
(define-constant err-missing (err u101))
(define-constant err-exists (err u102))
(define-constant err-low-balance (err u103))
(define-constant err-low-funds (err u104))
(define-constant err-bad-input (err u105))

;; Define data maps
(define-map resources 
  { vendor: principal, id: uint }
  { capacity: uint, rate: uint, active: bool })

(define-map balances principal uint)

;; Define variables
(define-data-var next-id uint u1)
(define-data-var state (string-ascii 20) "queued")
(define-data-var multiplier uint u100)
(define-data-var total-value uint u0)

;; List a quantum computing resource
(define-public (create-listing (capacity uint) (rate uint))
  (if (or (is-eq capacity u0) (is-eq rate u0))
      err-bad-input
      (let
        ((id (var-get next-id))
         (value (* capacity rate)))
        (map-insert resources 
          { vendor: tx-sender, id: id }
          { capacity: capacity, rate: rate, active: true })
        (var-set next-id (+ id u1))
        (var-set total-value (+ (var-get total-value) value))
        (ok id))))

;; Update resource availability
(define-public (toggle-availability (id uint) (active bool))
  (let
    ((resource (unwrap! (map-get? resources { vendor: tx-sender, id: id }) err-missing)))
    (map-set resources
      { vendor: tx-sender, id: id }
      (merge resource { active: active }))
    (ok true)))

;; Book a quantum computing resource
(define-public (book-resource (vendor principal) (id uint) (amt uint))
  (if (is-eq amt u0)
      err-bad-input
      (let
        ((resource (unwrap! (map-get? resources { vendor: vendor, id: id }) err-missing))
         (cost (* (get rate resource) amt)))
        (asserts! (get active resource) err-missing)
        (asserts! (<= cost (default-to u0 (map-get? balances tx-sender))) err-low-balance)
        (map-set balances tx-sender (- (default-to u0 (map-get? balances tx-sender)) cost))
        (map-set balances vendor (+ (default-to u0 (map-get? balances vendor)) cost))
        (ok true))))

;; Deposit balance
(define-public (add-funds (amt uint))
  (if (is-eq amt u0)
      err-bad-input
      (let
        ((user tx-sender))
        (try! (stx-transfer? amt user (as-contract tx-sender)))
        (map-set balances 
          user 
          (+ (default-to u0 (map-get? balances user)) amt))
        (ok true))))

;; Withdraw balance
(define-public (remove-funds (amt uint))
  (let
    ((user tx-sender)
     (user-bal (default-to u0 (map-get? balances user))))
    (asserts! (>= user-bal amt) err-low-funds)
    (try! (as-contract (stx-transfer? amt tx-sender user)))
    (map-set balances
      user
      (- user-bal amt))
    (ok true)))

;; Queue a job
(define-public (submit-job (vendor principal) (id uint) (data (string-ascii 1000)))
  (begin
    (try! (book-resource vendor id u1))
    (var-set state "queued")
    (print data)
    (ok true)))

;; Update job status (called by an authorized off-chain oracle)
(define-public (set-job-status (status (string-ascii 20)))
  (begin
    (asserts! (is-eq tx-sender owner) err-not-auth)
    (var-set state status)
    (ok true)))

;; Get job status
(define-read-only (fetch-job-status)
  (ok (var-get state)))

;; Update demand factor (called periodically by an authorized off-chain oracle)
(define-public (adjust-demand-factor (factor uint))
  (if (is-eq factor u0)
      err-bad-input
      (begin
        (asserts! (is-eq tx-sender owner) err-not-auth)
        (var-set multiplier factor)
        (ok true))))

;; Get current price for a resource
(define-read-only (calculate-dynamic-price (vendor principal) (id uint))
  (let
    ((resource (unwrap! (map-get? resources { vendor: vendor, id: id }) err-missing))
     (base (get rate resource))
     (factor (var-get multiplier)))
    (ok (* base (/ factor u100)))))

;; Get user balance
(define-read-only (get-balance (acct principal))
  (ok (default-to u0 (map-get? balances acct))))

;; Get resource details for a specific provider and resource ID
(define-read-only (get-listing-info (vendor principal) (id uint))
  (map-get? resources { vendor: vendor, id: id }))

;; Calculate total market value (using cumulative tracking)
(define-read-only (get-total-market-value)
  (ok (var-get total-value)))