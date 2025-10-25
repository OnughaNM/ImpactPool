;; ImpactPool - Social Impact Funding Platform
;; A decentralized impact investment protocol on Stacks

;; Constants
(define-constant contract-admin tx-sender)
(define-constant err-admin-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-program-not-active (err u104))
(define-constant err-program-finished (err u105))
(define-constant err-already-invested (err u106))
(define-constant err-unauthorized (err u107))

;; Data Variables
(define-data-var program-counter uint u0)
(define-data-var operating-fee-basis-points uint u200) ;; 2% (in basis points)

;; Data Maps
(define-map impact-programs
  uint
  {
    program-title: (string-ascii 50),
    program-description: (string-ascii 500),
    lead-organization: principal,
    capital-pool: uint,
    total-investments: uint,
    started-at: uint,
    concludes-at: uint,
    is-active: bool,
    is-finalized: bool
  }
)

(define-map outcomes
  { program-id: uint, outcome-id: uint }
  {
    implementer: principal,
    program-title: (string-ascii 50),
    program-description: (string-ascii 500),
    capital-disbursed: uint,
    investor-count: uint,
    is-active: bool
  }
)

(define-map outcome-counter
  uint
  uint
)

(define-map investment-records
  { program-id: uint, outcome-id: uint, investor: principal }
  {
    investment-value: uint,
    invested-at: uint
  }
)

(define-map outcome-investors
  { program-id: uint, outcome-id: uint }
  (list 1000 principal)
)

;; Read-only functions
(define-read-only (get-impact-program (program-id uint))
  (map-get? impact-programs program-id)
)

(define-read-only (get-outcome (program-id uint) (outcome-id uint))
  (map-get? outcomes { program-id: program-id, outcome-id: outcome-id })
)

(define-read-only (get-investment-record (program-id uint) (outcome-id uint) (investor principal))
  (map-get? investment-records { program-id: program-id, outcome-id: outcome-id, investor: investor })
)

(define-read-only (get-program-counter)
  (var-get program-counter)
)

(define-read-only (get-outcome-count (program-id uint))
  (default-to u0 (map-get? outcome-counter program-id))
)

;; Helper function for square root using lookup table approach
;; This calculates sqrt for common investor count values
(define-read-only (derive-sqrt (n uint))
  (if (<= n u1)
    n
    (if (<= n u4)
      u2
      (if (<= n u9)
        u3
        (if (<= n u16)
          u4
          (if (<= n u25)
            u5
            (if (<= n u36)
              u6
              (if (<= n u49)
                u7
                (if (<= n u64)
                  u8
                  (if (<= n u81)
                    u9
                    (if (<= n u100)
                      u10
                      (if (<= n u144)
                        u12
                        (if (<= n u196)
                          u14
                          (if (<= n u256)
                            u16
                            (if (<= n u400)
                              u20
                              (if (<= n u625)
                                u25
                                (if (<= n u900)
                                  u30
                                  (if (<= n u1600)
                                    u40
                                    (if (<= n u2500)
                                      u50
                                      (if (<= n u10000)
                                        u100
                                        (if (<= n u40000)
                                          u200
                                          (if (<= n u90000)
                                            u300
                                            (if (<= n u160000)
                                              u400
                                              (if (<= n u1000000)
                                                u1000
                                                u1000
                                              )
                                            )
                                          )
                                        )
                                      )
                                    )
                                  )
                                )
                              )
                            )
                          )
                        )
                      )
                    )
                  )
                )
              )
            )
          )
        )
      )
    )
  )
)

;; Calculate leverage multiplier for an outcome using quadratic formula
(define-read-only (calculate-leverage-multiplier (program-id uint) (outcome-id uint))
  (let
    (
      (program-info (unwrap! (get-impact-program program-id) u0))
      (outcome-info (unwrap! (get-outcome program-id outcome-id) u0))
      (available-capital (get capital-pool program-info))
      (num-investors (get investor-count outcome-info))
    )
    ;; Quadratic funding formula: sqrt(investor-count) * base-amount
    ;; In production, calculate sum of sqrt of individual investments
    (if (> num-investors u0)
      (* (derive-sqrt num-investors) u1000000) ;; 1 STX per sqrt of investors
      u0
    )
  )
)

;; Public functions

;; Initialize a new impact program
(define-public (establish-program 
  (program-title (string-ascii 50))
  (program-description (string-ascii 500))
  (duration-blocks uint))
  (let
    (
      (new-program-id (+ (var-get program-counter) u1))
      (started-at stacks-block-height)
      (concludes-at (+ stacks-block-height duration-blocks))
    )
    (map-set impact-programs new-program-id {
      program-title: program-title,
      program-description: program-description,
      lead-organization: tx-sender,
      capital-pool: u0,
      total-investments: u0,
      started-at: started-at,
      concludes-at: concludes-at,
      is-active: true,
      is-finalized: false
    })
    (var-set program-counter new-program-id)
    (map-set outcome-counter new-program-id u0)
    (ok new-program-id)
  )
)

;; Contribute to capital pool
(define-public (allocate-capital (program-id uint) (amount uint))
  (let
    (
      (program-info (unwrap! (get-impact-program program-id) err-not-found))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set impact-programs program-id
      (merge program-info { capital-pool: (+ (get capital-pool program-info) amount) })
    )
    (ok true)
  )
)

;; Add an outcome to an impact program
(define-public (define-outcome
  (program-id uint)
  (program-title (string-ascii 50))
  (program-description (string-ascii 500)))
  (let
    (
      (program-info (unwrap! (get-impact-program program-id) err-not-found))
      (current-outcome-count (get-outcome-count program-id))
      (new-outcome-id (+ current-outcome-count u1))
    )
    (asserts! (get is-active program-info) err-program-not-active)
    (asserts! (< stacks-block-height (get concludes-at program-info)) err-program-finished)
    
    (map-set outcomes 
      { program-id: program-id, outcome-id: new-outcome-id }
      {
        implementer: tx-sender,
        program-title: program-title,
        program-description: program-description,
        capital-disbursed: u0,
        investor-count: u0,
        is-active: true
      }
    )
    (map-set outcome-counter program-id new-outcome-id)
    (ok new-outcome-id)
  )
)

;; Make impact investment for an outcome
(define-public (make-investment (program-id uint) (outcome-id uint) (amount uint))
  (let
    (
      (program-info (unwrap! (get-impact-program program-id) err-not-found))
      (outcome-info (unwrap! (get-outcome program-id outcome-id) err-not-found))
      (existing-investment (get-investment-record program-id outcome-id tx-sender))
    )
    (asserts! (get is-active program-info) err-program-not-active)
    (asserts! (>= stacks-block-height (get started-at program-info)) err-program-not-active)
    (asserts! (< stacks-block-height (get concludes-at program-info)) err-program-finished)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (is-none existing-investment) err-already-invested)
    
    ;; Transfer STX to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    ;; Record investment
    (map-set investment-records
      { program-id: program-id, outcome-id: outcome-id, investor: tx-sender }
      { investment-value: amount, invested-at: stacks-block-height }
    )
    
    ;; Update outcome stats
    (map-set outcomes
      { program-id: program-id, outcome-id: outcome-id }
      (merge outcome-info {
        capital-disbursed: (+ (get capital-disbursed outcome-info) amount),
        investor-count: (+ (get investor-count outcome-info) u1)
      })
    )
    
    ;; Update program stats
    (map-set impact-programs program-id
      (merge program-info {
        total-investments: (+ (get total-investments program-info) amount)
      })
    )
    
    (ok true)
  )
)

;; Finalize impact program and enable distributions
(define-public (finalize-program (program-id uint))
  (let
    (
      (program-info (unwrap! (get-impact-program program-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get lead-organization program-info)) err-unauthorized)
    (asserts! (>= stacks-block-height (get concludes-at program-info)) err-program-not-active)
    (asserts! (not (get is-finalized program-info)) err-already-exists)
    
    (map-set impact-programs program-id
      (merge program-info { is-finalized: true, is-active: false })
    )
    (ok true)
  )
)

;; Distribute capital (for outcome implementers after program finalizes)
(define-public (distribute-capital (program-id uint) (outcome-id uint))
  (let
    (
      (program-info (unwrap! (get-impact-program program-id) err-not-found))
      (outcome-info (unwrap! (get-outcome program-id outcome-id) err-not-found))
      (leverage-multiplier (calculate-leverage-multiplier program-id outcome-id))
      (total-distribution (+ (get capital-disbursed outcome-info) leverage-multiplier))
    )
    (asserts! (is-eq tx-sender (get implementer outcome-info)) err-unauthorized)
    (asserts! (get is-finalized program-info) err-program-not-active)
    
    ;; Transfer funds from contract to outcome implementer
    (try! (as-contract (stx-transfer? total-distribution tx-sender (get implementer outcome-info))))
    
    ;; Mark outcome as inactive
    (map-set outcomes
      { program-id: program-id, outcome-id: outcome-id }
      (merge outcome-info { is-active: false })
    )
    
    (ok total-distribution)
  )
)

;; Admin function to adjust operating fee
(define-public (adjust-operating-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-admin) err-admin-only)
    (asserts! (<= new-fee u1000) err-invalid-amount) ;; Max 10%
    (var-set operating-fee-basis-points new-fee)
    (ok true)
  )
)