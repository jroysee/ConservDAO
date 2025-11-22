;; title: ConservDAO
;; version: 1.0.0
;; summary: Natural resource protection voting contract
;; description: Community-driven wildlife management decisions and conservation
;; priority setting via token-weighted governance mechanics

;; traits
;;

;; token definitions
;; Governance token for voting weight
(define-fungible-token conserv-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-voted (err u102))
(define-constant err-proposal-inactive (err u103))
(define-constant err-insufficient-tokens (err u104))
(define-constant err-voting-closed (err u105))
(define-constant err-unauthorized (err u106))
(define-constant err-invalid-amount (err u107))

;; Proposal status constants
(define-constant status-active u1)
(define-constant status-passed u2)
(define-constant status-rejected u3)
(define-constant status-executed u4)

;; Voting parameters
(define-constant min-proposal-tokens u100) ;; Minimum tokens to create proposal
(define-constant voting-period u1440) ;; ~10 days in blocks (assuming 10 min blocks)
(define-constant quorum-percentage u20) ;; 20% of total supply needed

;; data vars
(define-data-var proposal-counter uint u0)
(define-data-var total-token-supply uint u0)

;; data maps

;; Stores proposal details
(define-map proposals
    uint
    {
        proposer: principal,
        title: (string-ascii 100),
        description: (string-ascii 500),
        conservation-target: (string-ascii 100),
        votes-for: uint,
        votes-against: uint,
        start-block: uint,
        end-block: uint,
        status: uint,
        executed: bool
    }
)

;; Tracks individual votes to prevent double voting
(define-map votes
    { proposal-id: uint, voter: principal }
    { vote-amount: uint, support: bool }
)

;; Token balances for governance
(define-map token-balances
    principal
    uint
)

;; Member registration
(define-map members
    principal
    { registered: bool, joined-at: uint }
)

;; public functions

;; Initialize contract and mint initial tokens to deployer
(define-public (initialize (initial-supply uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> initial-supply u0) err-invalid-amount)
        (try! (ft-mint? conserv-token initial-supply tx-sender))
        (map-set token-balances tx-sender initial-supply)
        (var-set total-token-supply initial-supply)
        (ok true)
    )
)

;; Register as a DAO member
(define-public (register-member)
    (begin
        (map-set members tx-sender {
            registered: true,
            joined-at: stacks-block-height
        })
        (ok true)
    )
)

;; Mint new governance tokens (owner only for initial distribution)
(define-public (mint-tokens (amount uint) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> amount u0) err-invalid-amount)
        (try! (ft-mint? conserv-token amount recipient))
        (map-set token-balances
            recipient
            (+ (get-token-balance recipient) amount)
        )
        (var-set total-token-supply (+ (var-get total-token-supply) amount))
        (ok true)
    )
)

;; Transfer governance tokens
(define-public (transfer-tokens (amount uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-unauthorized)
        (asserts! (>= (get-token-balance sender) amount) err-insufficient-tokens)
        (try! (ft-transfer? conserv-token amount sender recipient))
        (map-set token-balances sender (- (get-token-balance sender) amount))
        (map-set token-balances recipient (+ (get-token-balance recipient) amount))
        (ok true)
    )
)

;; Create a new conservation proposal
(define-public (create-proposal
    (title (string-ascii 100))
    (description (string-ascii 500))
    (conservation-target (string-ascii 100))
)
    (let
        (
            (proposer-balance (get-token-balance tx-sender))
            (proposal-id (+ (var-get proposal-counter) u1))
        )
        (asserts! (>= proposer-balance min-proposal-tokens) err-insufficient-tokens)
        (map-set proposals proposal-id {
            proposer: tx-sender,
            title: title,
            description: description,
            conservation-target: conservation-target,
            votes-for: u0,
            votes-against: u0,
            start-block: stacks-block-height,
            end-block: (+ stacks-block-height voting-period),
            status: status-active,
            executed: false
        })
        (var-set proposal-counter proposal-id)
        (ok proposal-id)
    )
)

;; Cast a vote on a proposal
(define-public (vote (proposal-id uint) (support bool))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
            (voter-balance (get-token-balance tx-sender))
            (existing-vote (map-get? votes { proposal-id: proposal-id, voter: tx-sender }))
        )
        (asserts! (is-none existing-vote) err-already-voted)
        (asserts! (is-eq (get status proposal) status-active) err-proposal-inactive)
        (asserts! (<= stacks-block-height (get end-block proposal)) err-voting-closed)
        (asserts! (> voter-balance u0) err-insufficient-tokens)

        ;; Record the vote
        (map-set votes
            { proposal-id: proposal-id, voter: tx-sender }
            { vote-amount: voter-balance, support: support }
        )

        ;; Update vote tallies
        (map-set proposals proposal-id
            (merge proposal {
                votes-for: (if support
                    (+ (get votes-for proposal) voter-balance)
                    (get votes-for proposal)
                ),
                votes-against: (if (not support)
                    (+ (get votes-against proposal) voter-balance)
                    (get votes-against proposal)
                )
            })
        )
        (ok true)
    )
)

;; Finalize a proposal after voting period ends
(define-public (finalize-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
            (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
            (quorum-required (/ (* (var-get total-token-supply) quorum-percentage) u100))
        )
        (asserts! (is-eq (get status proposal) status-active) err-proposal-inactive)
        (asserts! (> stacks-block-height (get end-block proposal)) err-voting-closed)

        ;; Check if quorum was met and determine outcome
        (if (>= total-votes quorum-required)
            (if (> (get votes-for proposal) (get votes-against proposal))
                (map-set proposals proposal-id (merge proposal { status: status-passed }))
                (map-set proposals proposal-id (merge proposal { status: status-rejected }))
            )
            (map-set proposals proposal-id (merge proposal { status: status-rejected }))
        )
        (ok true)
    )
)

;; Execute a passed proposal (mark as executed)
(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
        )
        (asserts! (is-eq (get status proposal) status-passed) err-proposal-inactive)
        (asserts! (not (get executed proposal)) err-proposal-inactive)

        (map-set proposals proposal-id
            (merge proposal {
                status: status-executed,
                executed: true
            })
        )
        (ok true)
    )
)

;; read only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

;; Get vote details for a specific voter on a proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Get token balance for an address
(define-read-only (get-token-balance (account principal))
    (default-to u0 (map-get? token-balances account))
)

;; Get total token supply
(define-read-only (get-total-supply)
    (ok (var-get total-token-supply))
)

;; Get current proposal counter
(define-read-only (get-proposal-count)
    (ok (var-get proposal-counter))
)

;; Check if address is a registered member
(define-read-only (is-member (account principal))
    (default-to false
        (get registered (map-get? members account))
    )
)

;; Get member details
(define-read-only (get-member (account principal))
    (map-get? members account)
)

;; Check if proposal voting is still active
(define-read-only (is-voting-active (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal (and
            (is-eq (get status proposal) status-active)
            (<= stacks-block-height (get end-block proposal))
        )
        false
    )
)

;; Calculate current voting results for a proposal
(define-read-only (get-voting-results (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal (ok {
            votes-for: (get votes-for proposal),
            votes-against: (get votes-against proposal),
            total-votes: (+ (get votes-for proposal) (get votes-against proposal)),
            status: (get status proposal)
        })
        err-not-found
    )
)

;; private functions
;; None required for this implementation
