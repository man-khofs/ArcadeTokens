
;; title: ArcadeTokens
;; version: 1.0.0
;; summary: Token reward distribution smart contract for gaming center visit and spending rewards
;; description: ArcadeTokens allows gaming centers to reward customers with tokens for visits and spending

;; traits
;; Note: SIP-010 trait compliance can be added later if needed

;; token definitions
(define-fungible-token arcade-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-gaming-center-not-registered (err u104))
(define-constant err-gaming-center-already-registered (err u105))
(define-constant err-visit-already-rewarded (err u106))

;; Token metadata
(define-constant token-name "ArcadeTokens")
(define-constant token-symbol "ARCD")
(define-constant token-decimals u6)

;; Reward rates (in micro-tokens)
(define-constant visit-reward u1000000) ;; 1 token per visit
(define-constant spending-reward-rate u100) ;; 100 micro-tokens per STX spent

;; data vars
(define-data-var token-uri (optional (string-utf8 256)) none)
(define-data-var total-supply uint u0)

;; data maps
;; Gaming centers that can distribute rewards
(define-map gaming-centers principal bool)

;; Track daily visits per user per gaming center to prevent abuse
(define-map daily-visits {user: principal, gaming-center: principal, day: uint} bool)

;; Track total tokens earned by each user
(define-map user-rewards principal uint)

;; Track total rewards distributed by each gaming center
(define-map gaming-center-rewards principal uint)

;; public functions

;; Register a gaming center (only contract owner can do this)
(define-public (register-gaming-center (gaming-center principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? gaming-centers gaming-center)) err-gaming-center-already-registered)
    (map-set gaming-centers gaming-center true)
    (ok true)))

;; Remove a gaming center (only contract owner can do this)
(define-public (unregister-gaming-center (gaming-center principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-delete gaming-centers gaming-center)
    (ok true)))

;; Reward user for visiting a gaming center (once per day per center)
(define-public (reward-visit (user principal))
  (let ((gaming-center tx-sender)
        (current-day (/ block-height u144)) ;; Approximate days (144 blocks per day)
        (visit-key {user: user, gaming-center: gaming-center, day: current-day}))
    (begin
      (asserts! (default-to false (map-get? gaming-centers gaming-center)) err-gaming-center-not-registered)
      (asserts! (is-none (map-get? daily-visits visit-key)) err-visit-already-rewarded)
      
      ;; Mark visit as rewarded
      (map-set daily-visits visit-key true)
      
      ;; Mint tokens to user
      (try! (ft-mint? arcade-token visit-reward user))
      
      ;; Update total supply
      (var-set total-supply (+ (var-get total-supply) visit-reward))
      
      ;; Update user rewards
      (map-set user-rewards user 
        (+ (default-to u0 (map-get? user-rewards user)) visit-reward))
      
      ;; Update gaming center rewards
      (map-set gaming-center-rewards gaming-center 
        (+ (default-to u0 (map-get? gaming-center-rewards gaming-center)) visit-reward))
      
      (ok visit-reward))))

;; Reward user for spending at a gaming center
(define-public (reward-spending (user principal) (amount-spent uint))
  (let ((gaming-center tx-sender)
        (reward-amount (* amount-spent spending-reward-rate)))
    (begin
      (asserts! (default-to false (map-get? gaming-centers gaming-center)) err-gaming-center-not-registered)
      (asserts! (> amount-spent u0) err-invalid-amount)
      
      ;; Mint tokens to user
      (try! (ft-mint? arcade-token reward-amount user))
      
      ;; Update total supply
      (var-set total-supply (+ (var-get total-supply) reward-amount))
      
      ;; Update user rewards
      (map-set user-rewards user 
        (+ (default-to u0 (map-get? user-rewards user)) reward-amount))
      
      ;; Update gaming center rewards
      (map-set gaming-center-rewards gaming-center 
        (+ (default-to u0 (map-get? gaming-center-rewards gaming-center)) reward-amount))
      
      (ok reward-amount))))

;; Transfer tokens between users
(define-public (transfer (amount uint) (from principal) (to principal) (memo (optional (buff 34))))
  (begin
    (asserts! (or (is-eq from tx-sender) (is-eq from contract-caller)) err-not-token-owner)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-transfer? arcade-token amount from to))
    (match memo to-print (print to-print) 0x)
    (ok true)))

;; Burn tokens (reduce total supply)
(define-public (burn (amount uint) (owner principal))
  (begin
    (asserts! (or (is-eq owner tx-sender) (is-eq owner contract-caller)) err-not-token-owner)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-burn? arcade-token amount owner))
    (var-set total-supply (- (var-get total-supply) amount))
    (ok true)))

;; Set token URI (only contract owner)
(define-public (set-token-uri (value (string-utf8 256)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set token-uri (some value))
    (ok (some value))))

;; read only functions

;; Get token name
(define-read-only (get-name)
  (ok token-name))

;; Get token symbol
(define-read-only (get-symbol)
  (ok token-symbol))

;; Get token decimals
(define-read-only (get-decimals)
  (ok token-decimals))

;; Get balance of a principal
(define-read-only (get-balance (who principal))
  (ok (ft-get-balance arcade-token who)))

;; Get total supply
(define-read-only (get-total-supply)
  (ok (var-get total-supply)))

;; Get token URI
(define-read-only (get-token-uri)
  (ok (var-get token-uri)))

;; Check if a principal is a registered gaming center
(define-read-only (is-gaming-center (who principal))
  (default-to false (map-get? gaming-centers who)))

;; Get total rewards earned by a user
(define-read-only (get-user-rewards (user principal))
  (default-to u0 (map-get? user-rewards user)))

;; Get total rewards distributed by a gaming center
(define-read-only (get-gaming-center-rewards (gaming-center principal))
  (default-to u0 (map-get? gaming-center-rewards gaming-center)))

;; Check if a user has already been rewarded for visiting today
(define-read-only (has-visited-today (user principal) (gaming-center principal))
  (let ((current-day (/ block-height u144))
        (visit-key {user: user, gaming-center: gaming-center, day: current-day}))
    (default-to false (map-get? daily-visits visit-key))))

;; Get current day (for testing and reference)
(define-read-only (get-current-day)
  (/ block-height u144))

;; private functions

;; Helper function to validate principals (not currently used but available for future features)
(define-private (is-valid-principal (who principal))
  (not (is-eq who 'SP000000000000000000002Q6VF78)))
