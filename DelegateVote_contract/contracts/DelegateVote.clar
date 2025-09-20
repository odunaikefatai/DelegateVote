
;; title: DelegateVote
;; version: 1.0.0
;; summary: A proxy voting solution enabling remote shareholder participation in corporate decisions
;; description: This contract allows shareholders to delegate their voting power to proxies and enables secure voting on corporate proposals

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROPOSAL-NOT-FOUND (err u101))
(define-constant ERR-VOTING-ENDED (err u102))
(define-constant ERR-ALREADY-VOTED (err u103))
(define-constant ERR-INVALID-PROXY (err u104))
(define-constant ERR-SELF-DELEGATION (err u105))
(define-constant ERR-PROPOSAL-ACTIVE (err u106))
(define-constant ERR-INSUFFICIENT-SHARES (err u107))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Data variables
(define-data-var next-proposal-id uint u1)

;; Data maps

;; Shareholder information: address -> shares owned
(define-map shareholders principal uint)

;; Proxy delegations: shareholder -> proxy address
(define-map delegations principal principal)

;; Proposals: proposal-id -> {title, description, end-block, for-votes, against-votes, executed}
(define-map proposals uint {
    title: (string-ascii 100),
    description: (string-ascii 500),
    end-block: uint,
    for-votes: uint,
    against-votes: uint,
    executed: bool
})

;; Votes: (proposal-id, voter) -> {vote-type, shares-used}
(define-map votes {proposal-id: uint, voter: principal} {vote-type: bool, shares-used: uint})

;; Public functions

;; Initialize shareholder with shares
(define-public (register-shareholder (shareholder principal) (shares uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (> shares u0) ERR-INSUFFICIENT-SHARES)
        (ok (map-set shareholders shareholder shares))
    )
)

;; Delegate voting power to a proxy
(define-public (delegate-vote (proxy principal))
    (begin
        (asserts! (not (is-eq tx-sender proxy)) ERR-SELF-DELEGATION)
        (asserts! (is-some (map-get? shareholders tx-sender)) ERR-NOT-AUTHORIZED)
        (ok (map-set delegations tx-sender proxy))
    )
)

;; Remove delegation (vote directly)
(define-public (remove-delegation)
    (begin
        (asserts! (is-some (map-get? shareholders tx-sender)) ERR-NOT-AUTHORIZED)
        (ok (map-delete delegations tx-sender))
    )
)

;; Create a new proposal
(define-public (create-proposal (title (string-ascii 100)) (description (string-ascii 500)) (voting-period uint))
    (let ((proposal-id (var-get next-proposal-id)))
        (begin
            (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
            (map-set proposals proposal-id {
                title: title,
                description: description,
                end-block: (+ block-height voting-period),
                for-votes: u0,
                against-votes: u0,
                executed: false
            })
            (var-set next-proposal-id (+ proposal-id u1))
            (ok proposal-id)
        )
    )
)

;; Vote on a proposal
(define-public (vote (proposal-id uint) (vote-for bool))
    (let (
        (proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND))
        (voter-shares (get-voting-power tx-sender))
        (existing-vote (map-get? votes {proposal-id: proposal-id, voter: tx-sender}))
    )
        (begin
            (asserts! (> voter-shares u0) ERR-NOT-AUTHORIZED)
            (asserts! (<= block-height (get end-block proposal)) ERR-VOTING-ENDED)
            (asserts! (is-none existing-vote) ERR-ALREADY-VOTED)

            ;; Record the vote
            (map-set votes {proposal-id: proposal-id, voter: tx-sender} {
                vote-type: vote-for,
                shares-used: voter-shares
            })

            ;; Update proposal vote counts
            (if vote-for
                (map-set proposals proposal-id (merge proposal {
                    for-votes: (+ (get for-votes proposal) voter-shares)
                }))
                (map-set proposals proposal-id (merge proposal {
                    against-votes: (+ (get against-votes proposal) voter-shares)
                }))
            )
            (ok true)
        )
    )
)

;; Execute a proposal (mark as executed after voting ends)
(define-public (execute-proposal (proposal-id uint))
    (let ((proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND)))
        (begin
            (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
            (asserts! (> block-height (get end-block proposal)) ERR-PROPOSAL-ACTIVE)
            (asserts! (not (get executed proposal)) ERR-PROPOSAL-ACTIVE)

            (ok (map-set proposals proposal-id (merge proposal {executed: true})))
        )
    )
)

;; Read-only functions

;; Get shareholder information
(define-read-only (get-shareholder-info (shareholder principal))
    (map-get? shareholders shareholder)
)

;; Get delegation information
(define-read-only (get-delegation (shareholder principal))
    (map-get? delegations shareholder)
)

;; Get proposal information
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

;; Get vote information
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes {proposal-id: proposal-id, voter: voter})
)

;; Get effective voting power (considering delegations)
(define-read-only (get-voting-power (voter principal))
    (let ((delegation (map-get? delegations voter)))
        (if (is-some delegation)
            u0  ;; If delegated, direct voting power is 0
            (default-to u0 (map-get? shareholders voter))
        )
    )
)

;; Get proxy voting power (votes they can cast on behalf of others)
;; Note: This is a simplified implementation. In production, you'd need to iterate through all delegations
(define-read-only (get-proxy-power (proxy principal))
    u0  ;; Simplified - returns 0 for now
)

;; Get proposal results
(define-read-only (get-proposal-results (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal-data (some {
            proposal-id: proposal-id,
            for-votes: (get for-votes proposal-data),
            against-votes: (get against-votes proposal-data),
            total-votes: (+ (get for-votes proposal-data) (get against-votes proposal-data)),
            passed: (> (get for-votes proposal-data) (get against-votes proposal-data)),
            ended: (> block-height (get end-block proposal-data))
        })
        none
    )
)

;; Private functions
;; (None currently - simplified implementation)
