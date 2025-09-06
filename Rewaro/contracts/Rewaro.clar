;; Rewaro Smart Contract
;; A gaming rewards vault for handling player deposits, prize withdrawals, and tournament operations

;; Constants
(define-constant GAME_MASTER tx-sender)
(define-constant ERR_ACCESS_DENIED (err u200))
(define-constant ERR_INSUFFICIENT_COINS (err u201))
(define-constant ERR_INVALID_STAKE (err u202))
(define-constant ERR_VAULT_MAINTENANCE (err u203))
(define-constant ERR_PLAYER_ALREADY_VERIFIED (err u204))
(define-constant ERR_PLAYER_NOT_VERIFIED (err u205))

;; Data Variables
(define-data-var coin-reserves uint u0)
(define-data-var vault-under-maintenance bool false)
(define-data-var total-stakes uint u0)
(define-data-var total-prizes-claimed uint u0)

;; Data Maps
(define-map verified-players principal bool)
(define-map player-stakes principal uint)
(define-map prize-claims principal uint)

;; Private Functions
(define-private (is-player-verified (player principal))
  (default-to false (map-get? verified-players player)))

(define-private (is-game-master (player principal))
  (is-eq player GAME_MASTER))

;; Public Functions

;; Initialize game vault (can only be called once by game master)
(define-public (launch-game-vault)
  (begin
    (asserts! (is-game-master tx-sender) ERR_ACCESS_DENIED)
    (map-set verified-players GAME_MASTER true)
    (ok true)))

;; Stake coins in game vault
(define-public (stake-coins (coin-amount uint))
  (begin
    (asserts! (> coin-amount u0) ERR_INVALID_STAKE)
    (asserts! (not (var-get vault-under-maintenance)) ERR_VAULT_MAINTENANCE)
    (try! (stx-transfer? coin-amount tx-sender (as-contract tx-sender)))
    (var-set coin-reserves (+ (var-get coin-reserves) coin-amount))
    (var-set total-stakes (+ (var-get total-stakes) coin-amount))
    (map-set player-stakes tx-sender 
      (+ (default-to u0 (map-get? player-stakes tx-sender)) coin-amount))
    (ok coin-amount)))

;; Claim prize from game vault (verified players only)
(define-public (claim-prize (prize-amount uint))
  (begin
    (asserts! (> prize-amount u0) ERR_INVALID_STAKE)
    (asserts! (or (is-player-verified tx-sender) (is-game-master tx-sender)) ERR_ACCESS_DENIED)
    (asserts! (not (var-get vault-under-maintenance)) ERR_VAULT_MAINTENANCE)
    (asserts! (>= (var-get coin-reserves) prize-amount) ERR_INSUFFICIENT_COINS)
    (try! (as-contract (stx-transfer? prize-amount tx-sender tx-sender)))
    (var-set coin-reserves (- (var-get coin-reserves) prize-amount))
    (var-set total-prizes-claimed (+ (var-get total-prizes-claimed) prize-amount))
    (map-set prize-claims tx-sender 
      (+ (default-to u0 (map-get? prize-claims tx-sender)) prize-amount))
    (ok prize-amount)))

;; Emergency prize distribution (game master only)
(define-public (distribute-emergency-prize (prize-amount uint) (winner principal))
  (begin
    (asserts! (is-game-master tx-sender) ERR_ACCESS_DENIED)
    (asserts! (> prize-amount u0) ERR_INVALID_STAKE)
    (asserts! (>= (var-get coin-reserves) prize-amount) ERR_INSUFFICIENT_COINS)
    (try! (as-contract (stx-transfer? prize-amount tx-sender winner)))
    (var-set coin-reserves (- (var-get coin-reserves) prize-amount))
    (var-set total-prizes-claimed (+ (var-get total-prizes-claimed) prize-amount))
    (ok prize-amount)))

;; Verify player for prize claims
(define-public (verify-player (player principal))
  (begin
    (asserts! (is-game-master tx-sender) ERR_ACCESS_DENIED)
    (asserts! (not (is-player-verified player)) ERR_PLAYER_ALREADY_VERIFIED)
    (map-set verified-players player true)
    (ok true)))

;; Revoke player verification
(define-public (revoke-player-verification (player principal))
  (begin
    (asserts! (is-game-master tx-sender) ERR_ACCESS_DENIED)
    (asserts! (is-player-verified player) ERR_PLAYER_NOT_VERIFIED)
    (map-delete verified-players player)
    (ok true)))

;; Set vault maintenance mode
(define-public (set-maintenance-mode (maintenance-active bool))
  (begin
    (asserts! (is-game-master tx-sender) ERR_ACCESS_DENIED)
    (var-set vault-under-maintenance maintenance-active)
    (ok maintenance-active)))

;; Read-only Functions

;; Get coin reserves
(define-read-only (get-coin-reserves)
  (var-get coin-reserves))

;; Get vault statistics
(define-read-only (get-vault-stats)
  {
    reserves: (var-get coin-reserves),
    maintenance: (var-get vault-under-maintenance),
    total-stakes: (var-get total-stakes),
    total-prizes: (var-get total-prizes-claimed)
  })

;; Check if player is verified
(define-read-only (check-player-status (player principal))
  (is-player-verified player))

;; Get player stakes
(define-read-only (get-player-stakes (player principal))
  (default-to u0 (map-get? player-stakes player)))

;; Get player prize claims
(define-read-only (get-player-prizes (player principal))
  (default-to u0 (map-get? prize-claims player)))

;; Get game master
(define-read-only (get-game-master)
  GAME_MASTER)

;; Check maintenance status
(define-read-only (is-under-maintenance)
  (var-get vault-under-maintenance))