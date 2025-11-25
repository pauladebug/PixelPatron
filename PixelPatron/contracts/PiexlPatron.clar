;; PixelPatron - Tipping Service for Digital Artists
;; A simple smart contract for supporting artists with STX tips

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u100))
(define-constant err-invalid-amount (err u101))
(define-constant err-transfer-failed (err u102))
(define-constant err-artist-not-found (err u103))

;; Data Variables
(define-data-var platform-fee-percent uint u5) ;; 5% platform fee

;; Data Maps
(define-map artist-profiles
    principal
    {
        total-tips-received: uint,
        tip-count: uint,
        active: bool
    }
)

(define-map tip-history
    uint
    {
        from: principal,
        to: principal,
        amount: uint,
        timestamp: uint
    }
)

(define-data-var tip-counter uint u0)

;; Read-only functions

(define-read-only (get-artist-profile (artist principal))
    (ok (default-to 
        {total-tips-received: u0, tip-count: u0, active: false}
        (map-get? artist-profiles artist)
    ))
)

(define-read-only (get-tip-details (tip-id uint))
    (ok (map-get? tip-history tip-id))
)

(define-read-only (get-platform-fee)
    (ok (var-get platform-fee-percent))
)

(define-read-only (calculate-fee (amount uint))
    (ok (/ (* amount (var-get platform-fee-percent)) u100))
)

;; Public functions

(define-public (register-artist)
    (let
        (
            (caller tx-sender)
        )
        (ok (map-set artist-profiles caller
            {
                total-tips-received: u0,
                tip-count: u0,
                active: true
            }
        ))
    )
)

(define-public (tip-artist (artist principal) (amount uint))
    (let
        (
            (tipper tx-sender)
            (fee (/ (* amount (var-get platform-fee-percent)) u100))
            (artist-amount (- amount fee))
            (artist-data (default-to 
                {total-tips-received: u0, tip-count: u0, active: false}
                (map-get? artist-profiles artist)
            ))
            (current-tip-id (var-get tip-counter))
        )
        
        ;; Validate amount
        (asserts! (> amount u0) err-invalid-amount)
        
        ;; Transfer tip amount to artist
        (try! (stx-transfer? artist-amount tipper artist))
        
        ;; Transfer platform fee to contract owner
        (try! (stx-transfer? fee tipper contract-owner))
        
        ;; Update artist profile
        (map-set artist-profiles artist
            {
                total-tips-received: (+ (get total-tips-received artist-data) artist-amount),
                tip-count: (+ (get tip-count artist-data) u1),
                active: true
            }
        )
        
        ;; Record tip in history
        (map-set tip-history current-tip-id
            {
                from: tipper,
                to: artist,
                amount: artist-amount,
                timestamp: stacks-block-height
            }
        )
        
        ;; Increment tip counter
        (var-set tip-counter (+ current-tip-id u1))
        
        (ok {
            tip-id: current-tip-id,
            artist-received: artist-amount,
            platform-fee: fee
        })
    )
)

(define-public (deactivate-profile)
    (let
        (
            (caller tx-sender)
            (artist-data (unwrap! (map-get? artist-profiles caller) err-artist-not-found))
        )
        (ok (map-set artist-profiles caller
            (merge artist-data {active: false})
        ))
    )
)

;; Admin functions

(define-public (update-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
        (asserts! (<= new-fee u10) err-invalid-amount) ;; Max 10% fee
        (ok (var-set platform-fee-percent new-fee))
    )
)