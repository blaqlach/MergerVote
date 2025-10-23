;; title: MergerVote
;; version: 1.0.0
;; summary: M&A consensus protocol for corporate restructuring decisions
;; description: A smart contract that enables stakeholders to propose and vote on merger and acquisition proposals

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u101))
(define-constant ERR_PROPOSAL_EXPIRED (err u102))
(define-constant ERR_PROPOSAL_NOT_ACTIVE (err u103))
(define-constant ERR_ALREADY_VOTED (err u104))
(define-constant ERR_INVALID_VOTING_POWER (err u105))
(define-constant ERR_PROPOSAL_ALREADY_EXECUTED (err u106))
(define-constant ERR_QUORUM_NOT_REACHED (err u107))
(define-constant ERR_PROPOSAL_NOT_PASSED (err u108))

;; Minimum quorum percentage (30%)
(define-constant MIN_QUORUM_PERCENTAGE u30)

;; Data Variables
(define-data-var proposal-counter uint u0)
(define-data-var total-voting-power uint u0)

;; Data Maps

;; Stakeholder voting power
(define-map stakeholder-power
    principal
    uint
)

;; Proposal details
(define-map proposals
    uint ;; proposal-id
    {
        proposer: principal,
        title: (string-ascii 100),
        description: (string-ascii 500),
        target-company: (string-ascii 100),
        proposed-value: uint,
        votes-for: uint,
        votes-against: uint,
        start-block: uint,
        end-block: uint,
        executed: bool,
        passed: bool
    }
)

;; Track individual votes
(define-map votes
    {proposal-id: uint, voter: principal}
    {vote: bool, power: uint} ;; true = for, false = against
)

;; Public Functions

;; Initialize or update stakeholder voting power (only contract owner)
(define-public (set-stakeholder-power (stakeholder principal) (power uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
        (asserts! (> power u0) ERR_INVALID_VOTING_POWER)

        ;; Get current power if exists
        (let ((current-power (default-to u0 (map-get? stakeholder-power stakeholder))))
            ;; Update total voting power
            (var-set total-voting-power
                (+ (- (var-get total-voting-power) current-power) power))

            ;; Set new power
            (map-set stakeholder-power stakeholder power)
            (ok true)
        )
    )
)

;; Create a new M&A proposal
(define-public (create-proposal
    (title (string-ascii 100))
    (description (string-ascii 500))
    (target-company (string-ascii 100))
    (proposed-value uint)
    (duration-blocks uint))
    (let
        (
            (proposal-id (+ (var-get proposal-counter) u1))
            (voter-power (default-to u0 (map-get? stakeholder-power tx-sender)))
        )
        ;; Ensure sender has voting power
        (asserts! (> voter-power u0) ERR_NOT_AUTHORIZED)

        ;; Create proposal
        (map-set proposals proposal-id {
            proposer: tx-sender,
            title: title,
            description: description,
            target-company: target-company,
            proposed-value: proposed-value,
            votes-for: u0,
            votes-against: u0,
            start-block: stacks-block-height,
            end-block: (+ stacks-block-height duration-blocks),
            executed: false,
            passed: false
        })

        ;; Increment counter
        (var-set proposal-counter proposal-id)
        (ok proposal-id)
    )
)

;; Cast a vote on a proposal
(define-public (cast-vote (proposal-id uint) (vote-for bool))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
            (voter-power (unwrap! (map-get? stakeholder-power tx-sender) ERR_NOT_AUTHORIZED))
            (vote-key {proposal-id: proposal-id, voter: tx-sender})
        )
        ;; Check proposal is active
        (asserts! (>= stacks-block-height (get start-block proposal)) ERR_PROPOSAL_NOT_ACTIVE)
        (asserts! (<= stacks-block-height (get end-block proposal)) ERR_PROPOSAL_EXPIRED)

        ;; Check hasn't voted yet
        (asserts! (is-none (map-get? votes vote-key)) ERR_ALREADY_VOTED)

        ;; Record vote
        (map-set votes vote-key {vote: vote-for, power: voter-power})

        ;; Update proposal vote counts
        (map-set proposals proposal-id
            (merge proposal {
                votes-for: (if vote-for
                    (+ (get votes-for proposal) voter-power)
                    (get votes-for proposal)),
                votes-against: (if vote-for
                    (get votes-against proposal)
                    (+ (get votes-against proposal) voter-power))
            })
        )
        (ok true)
    )
)

;; Execute a passed proposal
(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
            (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
            (total-power (var-get total-voting-power))
            (quorum-required (/ (* total-power MIN_QUORUM_PERCENTAGE) u100))
        )
        ;; Check proposal has ended
        (asserts! (> stacks-block-height (get end-block proposal)) ERR_PROPOSAL_NOT_ACTIVE)

        ;; Check not already executed
        (asserts! (not (get executed proposal)) ERR_PROPOSAL_ALREADY_EXECUTED)

        ;; Check quorum is reached
        (asserts! (>= total-votes quorum-required) ERR_QUORUM_NOT_REACHED)

        ;; Check proposal passed (more votes for than against)
        (asserts! (> (get votes-for proposal) (get votes-against proposal)) ERR_PROPOSAL_NOT_PASSED)

        ;; Mark as executed and passed
        (map-set proposals proposal-id
            (merge proposal {
                executed: true,
                passed: true
            })
        )
        (ok true)
    )
)

;; Read-Only Functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

;; Get stakeholder voting power
(define-read-only (get-voting-power (stakeholder principal))
    (default-to u0 (map-get? stakeholder-power stakeholder))
)

;; Get vote information
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes {proposal-id: proposal-id, voter: voter})
)

;; Get total voting power in the system
(define-read-only (get-total-voting-power)
    (ok (var-get total-voting-power))
)

;; Get current proposal counter
(define-read-only (get-proposal-count)
    (ok (var-get proposal-counter))
)

;; Check if proposal is active
(define-read-only (is-proposal-active (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal (ok (and
            (>= stacks-block-height (get start-block proposal))
            (<= stacks-block-height (get end-block proposal))
            (not (get executed proposal))
        ))
        (ok false)
    )
)

;; Get proposal status
(define-read-only (get-proposal-status (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal
            (let
                (
                    (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
                    (total-power (var-get total-voting-power))
                    (quorum-required (/ (* total-power MIN_QUORUM_PERCENTAGE) u100))
                    (is-active (and
                        (>= stacks-block-height (get start-block proposal))
                        (<= stacks-block-height (get end-block proposal))
                    ))
                )
                (ok {
                    active: is-active,
                    executed: (get executed proposal),
                    passed: (get passed proposal),
                    votes-for: (get votes-for proposal),
                    votes-against: (get votes-against proposal),
                    total-votes: total-votes,
                    quorum-reached: (>= total-votes quorum-required),
                    quorum-required: quorum-required
                })
            )
        ERR_PROPOSAL_NOT_FOUND
    )
)
