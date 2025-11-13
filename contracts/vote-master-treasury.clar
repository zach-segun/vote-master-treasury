;; Title: VoteMaster Treasury - Next-Generation Governance Protocol
;;
;; Summary: 
;; Revolutionary community treasury management system featuring advanced 
;; democratic governance, sophisticated capital allocation mechanisms, and 
;; enterprise-grade security protocols built for the Stacks ecosystem.
;;
;; Description:
;; VoteMaster Treasury redefines decentralized finance governance by combining
;; cutting-edge voting algorithms with robust treasury management. This protocol
;; introduces innovative features that solve traditional DAO limitations:

;; PROTOCOL CONSTANTS

(define-constant CONTRACT_OWNER tx-sender)
(define-constant VERSION u1)

;; Error Codes - Comprehensive Error Handling System
(define-constant ERR_OWNER_ONLY (err u100))
(define-constant ERR_NOT_INITIALIZED (err u101))
(define-constant ERR_ALREADY_INITIALIZED (err u102))
(define-constant ERR_INSUFFICIENT_BALANCE (err u103))
(define-constant ERR_INVALID_AMOUNT (err u104))
(define-constant ERR_UNAUTHORIZED (err u105))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u106))
(define-constant ERR_PROPOSAL_EXPIRED (err u107))
(define-constant ERR_ALREADY_VOTED (err u108))
(define-constant ERR_BELOW_MINIMUM (err u109))
(define-constant ERR_LOCKED_PERIOD (err u110))
(define-constant ERR_TRANSFER_FAILED (err u111))
(define-constant ERR_INVALID_DURATION (err u112))
(define-constant ERR_ZERO_AMOUNT (err u113))
(define-constant ERR_INVALID_TARGET (err u114))
(define-constant ERR_INVALID_DESCRIPTION (err u115))

;; Protocol Configuration - Optimized for Production
(define-constant MIN_PROPOSAL_DURATION u144) ;; 24 hours minimum
(define-constant MAX_PROPOSAL_DURATION u20160) ;; 14 days maximum
(define-constant GOVERNANCE_TOKEN_DECIMALS u6) ;; Standard token decimals

;; PROTOCOL STATE VARIABLES

(define-data-var total-token-supply uint u0)
(define-data-var minimum-stake-amount uint u1000000) ;; 1 STX minimum
(define-data-var stake-lock-duration uint u1440) ;; 10 days lock period
(define-data-var protocol-initialized bool false)
(define-data-var last-treasury-update uint u0)
(define-data-var active-proposal-counter uint u0)

;; STORAGE MAPS - EFFICIENT DATA STRUCTURES

;; Governance Token Balances
(define-map governance-balances
  principal ;; Token holder address
  uint ;; Token balance amount
)

;; Staking Information Registry
(define-map staking-registry
  principal ;; Staker address
  {
    staked-amount: uint, ;; Amount currently staked
    unlock-height: uint, ;; Block height when unlocked
    reward-checkpoint: uint, ;; Last reward calculation block
  }
)

;; Proposal Database
(define-map proposal-database
  uint ;; Unique proposal identifier
  {
    creator: principal, ;; Proposal creator
    title: (string-ascii 256), ;; Proposal description
    requested-amount: uint, ;; Funding amount requested
    beneficiary: principal, ;; Payment recipient
    expiration-height: uint, ;; Proposal deadline
    is-executed: bool, ;; Execution status
    affirmative-votes: uint, ;; Yes vote tally
    negative-votes: uint, ;; No vote tally
  }
)

;; Voting Records
(define-map voting-records
  {
    proposal-id: uint,
    voter-address: principal,
  } ;; Composite key
  bool ;; Vote choice (true = yes)
)

;; INTERNAL UTILITY FUNCTIONS

;; Verifies contract ownership
(define-private (verify-contract-owner)
  (is-eq tx-sender CONTRACT_OWNER)
)

;; Ensures protocol initialization
(define-private (ensure-protocol-initialized)
  (ok (asserts! (var-get protocol-initialized) ERR_NOT_INITIALIZED))
)

;; Calculates user's voting power based on staked tokens
(define-private (compute-voting-power (user-address principal))
  (default-to u0 (map-get? governance-balances user-address))
)

;; Secure token transfer between accounts
(define-private (execute-token-transfer
    (from principal)
    (to principal)
    (amount uint)
  )
  (let (
      (sender-balance (default-to u0 (map-get? governance-balances from)))
      (receiver-balance (default-to u0 (map-get? governance-balances to)))
    )
    (asserts! (>= sender-balance amount) ERR_INSUFFICIENT_BALANCE)
    (map-set governance-balances from (- sender-balance amount))
    (map-set governance-balances to (+ receiver-balance amount))
    (ok true)
  )
)

;; Creates new governance tokens
(define-private (mint-governance-tokens
    (recipient principal)
    (amount uint)
  )
  (let ((current-balance (default-to u0 (map-get? governance-balances recipient))))
    (map-set governance-balances recipient (+ current-balance amount))
    (var-set total-token-supply (+ (var-get total-token-supply) amount))
    (ok true)
  )
)

;; Destroys governance tokens
(define-private (burn-governance-tokens
    (holder principal)
    (amount uint)
  )
  (let ((current-balance (default-to u0 (map-get? governance-balances holder))))
    (asserts! (>= current-balance amount) ERR_INSUFFICIENT_BALANCE)
    (map-set governance-balances holder (- current-balance amount))
    (var-set total-token-supply (- (var-get total-token-supply) amount))
    (ok true)
  )
)

;; PUBLIC PROTOCOL FUNCTIONS

;; Initializes the VoteMaster Treasury protocol
(define-public (initialize-protocol)
  (begin
    (asserts! (verify-contract-owner) ERR_OWNER_ONLY)
    (asserts! (not (var-get protocol-initialized)) ERR_ALREADY_INITIALIZED)
    (var-set protocol-initialized true)
    (ok true)
  )
)

;; Stakes STX tokens to receive governance tokens
(define-public (stake-tokens (stake-amount uint))
  (begin
    (try! (ensure-protocol-initialized))
    (asserts! (>= stake-amount (var-get minimum-stake-amount)) ERR_BELOW_MINIMUM)
    ;; Execute STX transfer to treasury
    (try! (stx-transfer? stake-amount tx-sender (as-contract tx-sender)))
    ;; Update staking registry
    (map-set staking-registry tx-sender {
      staked-amount: stake-amount,
      unlock-height: (+ stacks-block-height (var-get stake-lock-duration)),
      reward-checkpoint: stacks-block-height,
    })
    ;; Mint equivalent governance tokens
    (mint-governance-tokens tx-sender stake-amount)
  )
)

;; Unstakes tokens and withdraws STX
(define-public (unstake-tokens (withdrawal-amount uint))
  (begin
    (try! (ensure-protocol-initialized))
    (let ((staking-info (unwrap! (map-get? staking-registry tx-sender) ERR_UNAUTHORIZED)))
      (asserts! (>= stacks-block-height (get unlock-height staking-info))
        ERR_LOCKED_PERIOD
      )
      (asserts! (> withdrawal-amount u0) ERR_INVALID_AMOUNT)
      ;; Burn governance tokens
      (try! (burn-governance-tokens tx-sender withdrawal-amount))
      ;; Return STX to user
      (as-contract (stx-transfer? withdrawal-amount (as-contract tx-sender) tx-sender))
    )
  )
)

;; Creates a new treasury proposal
(define-public (submit-proposal
    (proposal-title (string-ascii 256))
    (funding-amount uint)
    (recipient-address principal)
    (voting-duration uint)
  )
  (begin
    (try! (ensure-protocol-initialized))
    ;; Input validation
    (asserts! (> (len proposal-title) u0) ERR_INVALID_DESCRIPTION)
    (asserts! (> funding-amount u0) ERR_ZERO_AMOUNT)
    (asserts! (not (is-eq recipient-address (as-contract tx-sender)))
      ERR_INVALID_TARGET
    )
    (asserts!
      (and
        (>= voting-duration MIN_PROPOSAL_DURATION)
        (<= voting-duration MAX_PROPOSAL_DURATION)
      )
      ERR_INVALID_DURATION
    )
    (let (
        (proposer-voting-power (unwrap! (map-get? governance-balances tx-sender) ERR_UNAUTHORIZED))
        (new-proposal-id (+ (var-get active-proposal-counter) u1))
      )
      (asserts! (> proposer-voting-power u0) ERR_UNAUTHORIZED)
      ;; Register new proposal
      (map-set proposal-database new-proposal-id {
        creator: tx-sender,
        title: proposal-title,
        requested-amount: funding-amount,
        beneficiary: recipient-address,
        expiration-height: (+ stacks-block-height voting-duration),
        is-executed: false,
        affirmative-votes: u0,
        negative-votes: u0,
      })
      (var-set active-proposal-counter new-proposal-id)
      (ok new-proposal-id)
    )
  )
)

;; Casts a vote on an active proposal
(define-public (cast-vote
    (proposal-id uint)
    (support-proposal bool)
  )
  (begin
    (try! (ensure-protocol-initialized))
    (let (
        (proposal-data (unwrap! (map-get? proposal-database proposal-id) ERR_PROPOSAL_NOT_FOUND))
        (voter-power (compute-voting-power tx-sender))
      )
      (asserts! (> voter-power u0) ERR_UNAUTHORIZED)
      (asserts! (< stacks-block-height (get expiration-height proposal-data))
        ERR_PROPOSAL_EXPIRED
      )
      (asserts!
        (is-none (map-get? voting-records {
          proposal-id: proposal-id,
          voter-address: tx-sender,
        }))
        ERR_ALREADY_VOTED
      )
      ;; Record the vote
      (map-set voting-records {
        proposal-id: proposal-id,
        voter-address: tx-sender,
      }
        support-proposal
      )
      ;; Update vote tallies
      (map-set proposal-database proposal-id
        (merge proposal-data {
          affirmative-votes: (if support-proposal
            (+ (get affirmative-votes proposal-data) voter-power)
            (get affirmative-votes proposal-data)
          ),
          negative-votes: (if support-proposal
            (get negative-votes proposal-data)
            (+ (get negative-votes proposal-data) voter-power)
          ),
        })
      )
      (ok true)
    )
  )
)

;; Executes an approved proposal
(define-public (execute-approved-proposal (proposal-id uint))
  (begin
    (try! (ensure-protocol-initialized))
    (let ((proposal-data (unwrap! (map-get? proposal-database proposal-id) ERR_PROPOSAL_NOT_FOUND)))
      (asserts! (not (get is-executed proposal-data)) ERR_UNAUTHORIZED)
      (asserts! (>= stacks-block-height (get expiration-height proposal-data))
        ERR_PROPOSAL_EXPIRED
      )
      (asserts!
        (> (get affirmative-votes proposal-data)
          (get negative-votes proposal-data)
        )
        ERR_UNAUTHORIZED
      )
      ;; Execute treasury payment
      (try! (as-contract (stx-transfer? (get requested-amount proposal-data) (as-contract tx-sender)
        (get beneficiary proposal-data)
      )))
      ;; Mark proposal as executed
      (map-set proposal-database proposal-id
        (merge proposal-data { is-executed: true })
      )
      (ok true)
    )
  )
)

;; READ-ONLY QUERY FUNCTIONS

;; Returns governance token balance for an account
(define-read-only (get-governance-balance (account principal))
  (ok (default-to u0 (map-get? governance-balances account)))
)

;; Returns total governance token supply
(define-read-only (get-total-token-supply)
  (ok (var-get total-token-supply))
)

;; Returns detailed proposal information
(define-read-only (get-proposal-details (proposal-id uint))
  (ok (map-get? proposal-database proposal-id))
)

;; Returns staking information for an account
(define-read-only (get-staking-details (account principal))
  (ok (map-get? staking-registry account))
)

;; Returns current protocol status
(define-read-only (get-protocol-status)
  (ok {
    initialized: (var-get protocol-initialized),
    total-proposals: (var-get active-proposal-counter),
    total-supply: (var-get total-token-supply),
    treasury-balance: (stx-get-balance (as-contract tx-sender)),
  })
)