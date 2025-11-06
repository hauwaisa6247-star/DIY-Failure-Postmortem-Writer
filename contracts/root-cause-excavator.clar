;; Root Cause Excavator Contract
;; Distinguishes between scope creep and existential dread
;; Records comprehensive failure postmortems for DIY projects

;; Constants for error handling
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-POSTMORTEM-NOT-FOUND (err u101))
(define-constant ERR-INVALID-SEVERITY (err u102))
(define-constant ERR-INVALID-ROOT-CAUSE (err u103))
(define-constant ERR-EMPTY-DESCRIPTION (err u104))
(define-constant ERR-EMPTY-PROJECT-NAME (err u105))
(define-constant ERR-ALREADY-EXISTS (err u106))
(define-constant ERR-INVALID-STATUS (err u107))

;; Root cause categories
(define-constant ROOT-CAUSE-SCOPE-CREEP u1)
(define-constant ROOT-CAUSE-POOR-PLANNING u2)
(define-constant ROOT-CAUSE-TECHNICAL-DEBT u3)
(define-constant ROOT-CAUSE-EXISTENTIAL-DREAD u4)
(define-constant ROOT-CAUSE-OVER-ENGINEERING u5)
(define-constant ROOT-CAUSE-UNDER-ESTIMATION u6)
(define-constant ROOT-CAUSE-DEPENDENCY-HELL u7)
(define-constant ROOT-CAUSE-MOTIVATION-LOSS u8)

;; Severity levels
(define-constant SEVERITY-LOW u1)
(define-constant SEVERITY-MEDIUM u2)
(define-constant SEVERITY-HIGH u3)
(define-constant SEVERITY-CRITICAL u4)

;; Status codes
(define-constant STATUS-DRAFT u1)
(define-constant STATUS-PUBLISHED u2)
(define-constant STATUS-ARCHIVED u3)

;; Data variables
(define-data-var postmortem-counter uint u0)
(define-data-var total-failures uint u0)

;; Data maps
(define-map postmortems
  { postmortem-id: uint }
  {
    project-name: (string-ascii 100),
    description: (string-utf8 500),
    root-cause: uint,
    severity: uint,
    owner: principal,
    created-at: uint,
    updated-at: uint,
    status: uint,
    lessons-learned: (string-utf8 300),
    impact-score: uint
  }
)

;; Track postmortems by owner
(define-map owner-postmortems
  { owner: principal, index: uint }
  { postmortem-id: uint }
)

(define-map owner-postmortem-count
  { owner: principal }
  { count: uint }
)

;; Track postmortems by root cause for analytics
(define-map root-cause-stats
  { root-cause: uint }
  { count: uint }
)

;; Track postmortems by severity for analytics
(define-map severity-stats
  { severity: uint }
  { count: uint }
)

;; Private helper functions

(define-private (is-valid-root-cause (cause uint))
  (and (>= cause ROOT-CAUSE-SCOPE-CREEP) (<= cause ROOT-CAUSE-MOTIVATION-LOSS))
)

(define-private (is-valid-severity (severity uint))
  (and (>= severity SEVERITY-LOW) (<= severity SEVERITY-CRITICAL))
)

(define-private (is-valid-status (status uint))
  (and (>= status STATUS-DRAFT) (<= status STATUS-ARCHIVED))
)

(define-private (increment-root-cause-stat (cause uint))
  (let (
    (current-count (default-to u0 (get count (map-get? root-cause-stats { root-cause: cause }))))
  )
    (map-set root-cause-stats
      { root-cause: cause }
      { count: (+ current-count u1) }
    )
  )
)

(define-private (increment-severity-stat (severity uint))
  (let (
    (current-count (default-to u0 (get count (map-get? severity-stats { severity: severity }))))
  )
    (map-set severity-stats
      { severity: severity }
      { count: (+ current-count u1) }
    )
  )
)

;; Public functions

;; Create a new postmortem report
(define-public (create-postmortem
  (project-name (string-ascii 100))
  (description (string-utf8 500))
  (root-cause uint)
  (severity uint)
  (lessons-learned (string-utf8 300))
  (impact-score uint)
)
  (let (
    (new-id (+ (var-get postmortem-counter) u1))
    (caller tx-sender)
    (current-block stacks-block-height)
    (owner-count (default-to u0 (get count (map-get? owner-postmortem-count { owner: caller }))))
  )
    ;; Validation
    (asserts! (> (len project-name) u0) ERR-EMPTY-PROJECT-NAME)
    (asserts! (> (len description) u0) ERR-EMPTY-DESCRIPTION)
    (asserts! (is-valid-root-cause root-cause) ERR-INVALID-ROOT-CAUSE)
    (asserts! (is-valid-severity severity) ERR-INVALID-SEVERITY)
    (asserts! (<= impact-score u100) ERR-INVALID-SEVERITY)

    ;; Store postmortem
    (map-set postmortems
      { postmortem-id: new-id }
      {
        project-name: project-name,
        description: description,
        root-cause: root-cause,
        severity: severity,
        owner: caller,
        created-at: current-block,
        updated-at: current-block,
        status: STATUS-DRAFT,
        lessons-learned: lessons-learned,
        impact-score: impact-score
      }
    )

    ;; Track by owner
    (map-set owner-postmortems
      { owner: caller, index: owner-count }
      { postmortem-id: new-id }
    )
    (map-set owner-postmortem-count
      { owner: caller }
      { count: (+ owner-count u1) }
    )

    ;; Update statistics
    (increment-root-cause-stat root-cause)
    (increment-severity-stat severity)
    (var-set postmortem-counter new-id)
    (var-set total-failures (+ (var-get total-failures) u1))

    (ok new-id)
  )
)

;; Publish a postmortem (change status from draft to published)
(define-public (publish-postmortem (postmortem-id uint))
  (let (
    (postmortem (unwrap! (map-get? postmortems { postmortem-id: postmortem-id }) ERR-POSTMORTEM-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender (get owner postmortem)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status postmortem) STATUS-DRAFT) ERR-INVALID-STATUS)

    (map-set postmortems
      { postmortem-id: postmortem-id }
      (merge postmortem { status: STATUS-PUBLISHED, updated-at: stacks-block-height })
    )
    (ok true)
  )
)

;; Update severity of a postmortem
(define-public (update-severity (postmortem-id uint) (new-severity uint))
  (let (
    (postmortem (unwrap! (map-get? postmortems { postmortem-id: postmortem-id }) ERR-POSTMORTEM-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender (get owner postmortem)) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-severity new-severity) ERR-INVALID-SEVERITY)

    (map-set postmortems
      { postmortem-id: postmortem-id }
      (merge postmortem { severity: new-severity, updated-at: stacks-block-height })
    )
    (ok true)
  )
)

;; Update lessons learned
(define-public (update-lessons (postmortem-id uint) (new-lessons (string-utf8 300)))
  (let (
    (postmortem (unwrap! (map-get? postmortems { postmortem-id: postmortem-id }) ERR-POSTMORTEM-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender (get owner postmortem)) ERR-NOT-AUTHORIZED)
    (asserts! (> (len new-lessons) u0) ERR-EMPTY-DESCRIPTION)

    (map-set postmortems
      { postmortem-id: postmortem-id }
      (merge postmortem { lessons-learned: new-lessons, updated-at: stacks-block-height })
    )
    (ok true)
  )
)

;; Archive a postmortem
(define-public (archive-postmortem (postmortem-id uint))
  (let (
    (postmortem (unwrap! (map-get? postmortems { postmortem-id: postmortem-id }) ERR-POSTMORTEM-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender (get owner postmortem)) ERR-NOT-AUTHORIZED)

    (map-set postmortems
      { postmortem-id: postmortem-id }
      (merge postmortem { status: STATUS-ARCHIVED, updated-at: stacks-block-height })
    )
    (ok true)
  )
)

;; Read-only functions

;; Get postmortem details
(define-read-only (get-postmortem (postmortem-id uint))
  (ok (map-get? postmortems { postmortem-id: postmortem-id }))
)

;; Get postmortem by owner and index
(define-read-only (get-owner-postmortem (owner principal) (index uint))
  (match (map-get? owner-postmortems { owner: owner, index: index })
    entry (get-postmortem (get postmortem-id entry))
    ERR-POSTMORTEM-NOT-FOUND
  )
)

;; Get owner's total postmortem count
(define-read-only (get-owner-postmortem-count (owner principal))
  (ok (default-to u0 (get count (map-get? owner-postmortem-count { owner: owner }))))
)

;; Get total number of postmortems
(define-read-only (get-total-postmortems)
  (ok (var-get postmortem-counter))
)

;; Get total failures tracked
(define-read-only (get-total-failures)
  (ok (var-get total-failures))
)

;; Get statistics for a specific root cause
(define-read-only (get-root-cause-stats (cause uint))
  (ok (default-to u0 (get count (map-get? root-cause-stats { root-cause: cause }))))
)

;; Get statistics for a specific severity
(define-read-only (get-severity-stats (severity uint))
  (ok (default-to u0 (get count (map-get? severity-stats { severity: severity }))))
)

;; Check if user owns a postmortem
(define-read-only (is-postmortem-owner (postmortem-id uint) (user principal))
  (match (map-get? postmortems { postmortem-id: postmortem-id })
    postmortem (ok (is-eq (get owner postmortem) user))
    ERR-POSTMORTEM-NOT-FOUND
  )
)

;; Get postmortem status
(define-read-only (get-postmortem-status (postmortem-id uint))
  (match (map-get? postmortems { postmortem-id: postmortem-id })
    postmortem (ok (get status postmortem))
    ERR-POSTMORTEM-NOT-FOUND
  )
)

;; title: root-cause-excavator
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

