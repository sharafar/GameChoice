
;; title: GameChoice
;; version: 1.0.0
;; summary: A voting system smart contract for gaming community decision-making
;; description: GameChoice allows community members to create polls, vote on gaming-related decisions,
;;              and manage the voting process with features like voting periods and result tracking.

;; traits
;;

;; token definitions
;;

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-poll-not-found (err u101))
(define-constant err-poll-ended (err u102))
(define-constant err-poll-not-ended (err u103))
(define-constant err-already-voted (err u104))
(define-constant err-invalid-option (err u105))
(define-constant err-poll-active (err u106))

;; data vars
(define-data-var poll-counter uint u0)

;; data maps
(define-map polls uint {
    title: (string-ascii 100),
    description: (string-ascii 500),
    creator: principal,
    options: (list 10 (string-ascii 100)),
    start-block: uint,
    end-block: uint,
    total-votes: uint,
    is-active: bool
})

(define-map poll-votes {poll-id: uint, option-index: uint} uint)
(define-map user-votes {poll-id: uint, voter: principal} uint)

;; public functions

;; Create a new poll
(define-public (create-poll 
    (title (string-ascii 100))
    (description (string-ascii 500))
    (options (list 10 (string-ascii 100)))
    (duration-blocks uint))
    (let ((poll-id (+ (var-get poll-counter) u1))
          (start-block block-height)
          (end-block (+ block-height duration-blocks)))
        (map-set polls poll-id {
            title: title,
            description: description,
            creator: tx-sender,
            options: options,
            start-block: start-block,
            end-block: end-block,
            total-votes: u0,
            is-active: true
        })
        (initialize-poll-votes poll-id (len options))
        (var-set poll-counter poll-id)
        (ok poll-id)))

;; Vote on a poll
(define-public (vote (poll-id uint) (option-index uint))
    (let ((poll-data (unwrap! (map-get? polls poll-id) err-poll-not-found)))
        (asserts! (get is-active poll-data) err-poll-ended)
        (asserts! (<= block-height (get end-block poll-data)) err-poll-ended)
        (asserts! (is-none (map-get? user-votes {poll-id: poll-id, voter: tx-sender})) err-already-voted)
        (asserts! (< option-index (len (get options poll-data))) err-invalid-option)
        
        (let ((current-option-votes (default-to u0 (map-get? poll-votes {poll-id: poll-id, option-index: option-index}))))
            (map-set poll-votes {poll-id: poll-id, option-index: option-index} (+ current-option-votes u1))
            (map-set polls poll-id 
                (merge poll-data {
                    total-votes: (+ (get total-votes poll-data) u1)
                }))
            (map-set user-votes {poll-id: poll-id, voter: tx-sender} option-index)
            (ok true))))

;; End a poll (only creator or contract owner can end)
(define-public (end-poll (poll-id uint))
    (let ((poll-data (unwrap! (map-get? polls poll-id) err-poll-not-found)))
        (asserts! (or (is-eq tx-sender (get creator poll-data)) 
                     (is-eq tx-sender contract-owner)) err-owner-only)
        (asserts! (get is-active poll-data) err-poll-not-ended)
        
        (map-set polls poll-id 
            (merge poll-data {is-active: false}))
        (ok true)))

;; read only functions

;; Get poll details
(define-read-only (get-poll (poll-id uint))
    (map-get? polls poll-id))

;; Get poll results
(define-read-only (get-poll-results (poll-id uint))
    (match (map-get? polls poll-id)
        poll-data (some {
            title: (get title poll-data),
            options: (get options poll-data),
            total-votes: (get total-votes poll-data),
            is-active: (get is-active poll-data)
        })
        none))

;; Get votes for a specific option
(define-read-only (get-option-votes (poll-id uint) (option-index uint))
    (default-to u0 (map-get? poll-votes {poll-id: poll-id, option-index: option-index})))

;; Check if user has voted on a poll
(define-read-only (has-user-voted (poll-id uint) (voter principal))
    (is-some (map-get? user-votes {poll-id: poll-id, voter: voter})))

;; Get user's vote for a poll
(define-read-only (get-user-vote (poll-id uint) (voter principal))
    (map-get? user-votes {poll-id: poll-id, voter: voter}))

;; Get total number of polls
(define-read-only (get-poll-count)
    (var-get poll-counter))

;; Check if poll is active
(define-read-only (is-poll-active (poll-id uint))
    (match (map-get? polls poll-id)
        poll-data (and (get is-active poll-data) 
                      (<= block-height (get end-block poll-data)))
        false))

;; private functions

;; Initialize vote counts for all options of a new poll
(define-private (initialize-poll-votes (poll-id uint) (num-options uint))
    (begin
        (if (> num-options u0) (map-set poll-votes {poll-id: poll-id, option-index: u0} u0) true)
        (if (> num-options u1) (map-set poll-votes {poll-id: poll-id, option-index: u1} u0) true)
        (if (> num-options u2) (map-set poll-votes {poll-id: poll-id, option-index: u2} u0) true)
        (if (> num-options u3) (map-set poll-votes {poll-id: poll-id, option-index: u3} u0) true)
        (if (> num-options u4) (map-set poll-votes {poll-id: poll-id, option-index: u4} u0) true)
        (if (> num-options u5) (map-set poll-votes {poll-id: poll-id, option-index: u5} u0) true)
        (if (> num-options u6) (map-set poll-votes {poll-id: poll-id, option-index: u6} u0) true)
        (if (> num-options u7) (map-set poll-votes {poll-id: poll-id, option-index: u7} u0) true)
        (if (> num-options u8) (map-set poll-votes {poll-id: poll-id, option-index: u8} u0) true)
        (if (> num-options u9) (map-set poll-votes {poll-id: poll-id, option-index: u9} u0) true)
        true))

