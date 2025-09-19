
;; title: GameFiRevenue
;; version: 1.0.0
;; summary: Synthetic assets smart contract for gaming metaverse and play-to-earn economy exposure
;; description: This contract manages synthetic gaming assets, revenue distribution, and play-to-earn mechanisms

;; traits
;; Note: SIP-010 trait would be imported in production environment

;; token definitions
(define-fungible-token gamefi-token)

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-AUTHORIZED (err u101))
(define-constant ERR-INSUFFICIENT-BALANCE (err u102))
(define-constant ERR-INVALID-AMOUNT (err u103))
(define-constant ERR-ASSET-NOT-FOUND (err u104))
(define-constant ERR-ALREADY-EXISTS (err u105))
(define-constant ERR-TRANSFER-FAILED (err u106))

(define-constant TOKEN-NAME "GameFi Revenue Token")
(define-constant TOKEN-SYMBOL "GFR")
(define-constant TOKEN-DECIMALS u6)
(define-constant INITIAL-SUPPLY u1000000000000) ;; 1M tokens with 6 decimals

;; data vars
(define-data-var token-uri (optional (string-utf8 256)) none)
(define-data-var total-supply uint INITIAL-SUPPLY)
(define-data-var revenue-pool uint u0)
(define-data-var next-asset-id uint u1)

;; data maps
(define-map synthetic-assets uint {
    name: (string-utf8 50),
    symbol: (string-utf8 10),
    price: uint,
    total-supply: uint,
    active: bool,
    creator: principal
})

(define-map user-assets principal (list 50 uint))
(define-map asset-balances {user: principal, asset-id: uint} uint)
(define-map revenue-shares principal uint)
(define-map authorized-minters principal bool)

;; Initialize contract
(begin
    (try! (ft-mint? gamefi-token INITIAL-SUPPLY CONTRACT-OWNER))
    (map-set authorized-minters CONTRACT-OWNER true)
)

;; public functions

;; Mint GameFi tokens (owner only)
(define-public (mint-tokens (amount uint) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        (try! (ft-mint? gamefi-token amount recipient))
        (var-set total-supply (+ (var-get total-supply) amount))
        (ok true)
    )
)

;; Transfer GameFi tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
    (begin
        (asserts! (or (is-eq tx-sender sender) (is-eq contract-caller sender)) ERR-NOT-AUTHORIZED)
        (ft-transfer? gamefi-token amount sender recipient)
    )
)

;; Create synthetic gaming asset
(define-public (create-synthetic-asset (name (string-utf8 50)) (symbol (string-utf8 10)) (initial-price uint) (supply uint))
    (let ((asset-id (var-get next-asset-id)))
        (asserts! (> supply u0) ERR-INVALID-AMOUNT)
        (asserts! (> initial-price u0) ERR-INVALID-AMOUNT)
        (map-set synthetic-assets asset-id {
            name: name,
            symbol: symbol,
            price: initial-price,
            total-supply: supply,
            active: true,
            creator: tx-sender
        })
        (var-set next-asset-id (+ asset-id u1))
        (ok asset-id)
    )
)

;; Buy synthetic asset
(define-public (buy-synthetic-asset (asset-id uint) (amount uint))
    (let (
        (asset (unwrap! (map-get? synthetic-assets asset-id) ERR-ASSET-NOT-FOUND))
        (price (get price asset))
        (total-cost (* amount price))
        (current-balance (default-to u0 (map-get? asset-balances {user: tx-sender, asset-id: asset-id})))
    )
        (asserts! (get active asset) ERR-ASSET-NOT-FOUND)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        (asserts! (>= (ft-get-balance gamefi-token tx-sender) total-cost) ERR-INSUFFICIENT-BALANCE)

        ;; Transfer payment to revenue pool
        (try! (ft-transfer? gamefi-token total-cost tx-sender (as-contract tx-sender)))
        (var-set revenue-pool (+ (var-get revenue-pool) total-cost))

        ;; Update user's asset balance
        (map-set asset-balances {user: tx-sender, asset-id: asset-id} (+ current-balance amount))

        ;; Add to user's asset list if not already there
        (let ((user-assets-list (default-to (list) (map-get? user-assets tx-sender))))
            (if (is-none (index-of user-assets-list asset-id))
                (map-set user-assets tx-sender (unwrap! (as-max-len? (append user-assets-list asset-id) u50) ERR-INVALID-AMOUNT))
                true
            )
        )

        (ok true)
    )
)

;; Sell synthetic asset
(define-public (sell-synthetic-asset (asset-id uint) (amount uint))
    (let (
        (asset (unwrap! (map-get? synthetic-assets asset-id) ERR-ASSET-NOT-FOUND))
        (price (get price asset))
        (total-value (* amount price))
        (current-balance (default-to u0 (map-get? asset-balances {user: tx-sender, asset-id: asset-id})))
    )
        (asserts! (get active asset) ERR-ASSET-NOT-FOUND)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        (asserts! (>= current-balance amount) ERR-INSUFFICIENT-BALANCE)

        ;; Update user's asset balance
        (map-set asset-balances {user: tx-sender, asset-id: asset-id} (- current-balance amount))

        ;; Transfer payment from revenue pool
        (try! (as-contract (ft-transfer? gamefi-token total-value tx-sender tx-sender)))
        (var-set revenue-pool (- (var-get revenue-pool) total-value))

        (ok true)
    )
)

;; Update asset price (creator only)
(define-public (update-asset-price (asset-id uint) (new-price uint))
    (let ((asset (unwrap! (map-get? synthetic-assets asset-id) ERR-ASSET-NOT-FOUND)))
        (asserts! (is-eq tx-sender (get creator asset)) ERR-NOT-AUTHORIZED)
        (asserts! (> new-price u0) ERR-INVALID-AMOUNT)
        (map-set synthetic-assets asset-id (merge asset {price: new-price}))
        (ok true)
    )
)

;; Distribute revenue to token holders
(define-public (distribute-revenue (recipients (list 50 principal)) (amounts (list 50 uint)))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (asserts! (is-eq (len recipients) (len amounts)) ERR-INVALID-AMOUNT)
        (fold distribute-to-recipient (zip recipients amounts) (ok u0))
    )
)

;; Add play-to-earn rewards
(define-public (add-play-to-earn-reward (player principal) (amount uint))
    (begin
        (asserts! (default-to false (map-get? authorized-minters tx-sender)) ERR-NOT-AUTHORIZED)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        (try! (ft-mint? gamefi-token amount player))
        (var-set total-supply (+ (var-get total-supply) amount))
        (ok true)
    )
)

;; Authorize minter
(define-public (authorize-minter (minter principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (map-set authorized-minters minter true)
        (ok true)
    )
)

;; Revoke minter authorization
(define-public (revoke-minter (minter principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (map-delete authorized-minters minter)
        (ok true)
    )
)

;; read only functions

;; Get token info
(define-read-only (get-name)
    (ok TOKEN-NAME)
)

(define-read-only (get-symbol)
    (ok TOKEN-SYMBOL)
)

(define-read-only (get-decimals)
    (ok TOKEN-DECIMALS)
)

(define-read-only (get-balance (who principal))
    (ok (ft-get-balance gamefi-token who))
)

(define-read-only (get-total-supply)
    (ok (ft-get-supply gamefi-token))
)

(define-read-only (get-token-uri)
    (ok (var-get token-uri))
)

;; Get synthetic asset info
(define-read-only (get-synthetic-asset (asset-id uint))
    (map-get? synthetic-assets asset-id)
)

;; Get user's asset balance
(define-read-only (get-asset-balance (user principal) (asset-id uint))
    (default-to u0 (map-get? asset-balances {user: user, asset-id: asset-id}))
)

;; Get user's assets
(define-read-only (get-user-assets (user principal))
    (default-to (list) (map-get? user-assets user))
)

;; Get revenue pool
(define-read-only (get-revenue-pool)
    (var-get revenue-pool)
)

;; Check if minter is authorized
(define-read-only (is-authorized-minter (minter principal))
    (default-to false (map-get? authorized-minters minter))
)

;; private functions

;; Helper function for revenue distribution
(define-private (distribute-to-recipient (recipient-amount {recipient: principal, amount: uint}) (previous-result (response uint uint)))
    (let (
        (recipient (get recipient recipient-amount))
        (amount (get amount recipient-amount))
    )
        (if (is-ok previous-result)
            (match (as-contract (ft-transfer? gamefi-token amount tx-sender recipient))
                success (ok u0)
                error (err error)
            )
            previous-result
        )
    )
)

;; Helper function to zip two lists
(define-private (zip (recipients (list 50 principal)) (amounts (list 50 uint)))
    (map create-recipient-amount-pair recipients amounts)
)

;; Helper function to create recipient-amount pairs
(define-private (create-recipient-amount-pair (recipient principal) (amount uint))
    {recipient: recipient, amount: amount}
)
