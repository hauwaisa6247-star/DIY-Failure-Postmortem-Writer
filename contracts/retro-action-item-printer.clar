;; Retro Action Item Printer Contract
;; Outputs 'do less next time' in 14 creative phrasings
;; Generates and tracks retrospective action items for failed projects

;; Constants for error handling
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-ACTION-ITEM-NOT-FOUND (err u201))
(define-constant ERR-INVALID-PRIORITY (err u202))
(define-constant ERR-INVALID-TEMPLATE (err u203))
(define-constant ERR-EMPTY-DESCRIPTION (err u204))
(define-constant ERR-ALREADY-COMPLETED (err u205))
(define-constant ERR-INVALID-REPORT-ID (err u206))
(define-constant ERR-ITEM-NOT-ACTIVE (err u207))

;; Priority levels
(define-constant PRIORITY-LOW u1)
(define-constant PRIORITY-MEDIUM u2)
(define-constant PRIORITY-HIGH u3)
(define-constant PRIORITY-CRITICAL u4)

;; Creative phrasing templates (14 variations)
(define-constant TEMPLATE-SCOPE-REDUCTION u1)  ;; "Trim the fat"
(define-constant TEMPLATE-REALISTIC-GOALS u2)   ;; "Set achievable milestones"
(define-constant TEMPLATE-SIMPLIFY u3)          ;; "Keep it simple, seriously"
(define-constant TEMPLATE-MVP-FOCUS u4)         ;; "Build MVP first"
(define-constant TEMPLATE-TIME-MANAGEMENT u5)   ;; "Allocate time wisely"
(define-constant TEMPLATE-STOP-FEATURE-CREEP u6) ;; "No more 'just one more feature'"
(define-constant TEMPLATE-BREAK-DOWN u7)        ;; "Decompose into smaller tasks"
(define-constant TEMPLATE-LEARN-FIRST u8)       ;; "Research before coding"
(define-constant TEMPLATE-REALISTIC-TIMELINE u9) ;; "Double your time estimates"
(define-constant TEMPLATE-DAILY-LIMIT u10)      ;; "Set daily scope boundaries"
(define-constant TEMPLATE-TECH-STACK u11)       ;; "Stick to known technologies"
(define-constant TEMPLATE-ACCOUNTABILITY u12)   ;; "Track progress honestly"
(define-constant TEMPLATE-REST u13)             ;; "Take breaks, avoid burnout"
(define-constant TEMPLATE-LESS-IS-MORE u14)     ;; "Do less, finish more"

;; Status constants
(define-constant STATUS-ACTIVE u1)
(define-constant STATUS-COMPLETED u2)
(define-constant STATUS-CANCELLED u3)

;; Data variables
(define-data-var action-item-counter uint u0)
(define-data-var total-completed-items uint u0)

;; Data maps
(define-map action-items
  { item-id: uint }
  {
    description: (string-utf8 300),
    template-id: uint,
    priority: uint,
    status: uint,
    postmortem-report-id: uint,
    owner: principal,
    created-at: uint,
    completed-at: (optional uint),
    notes: (string-utf8 200)
  }
)

;; Track action items by owner
(define-map owner-action-items
  { owner: principal, index: uint }
  { item-id: uint }
)

(define-map owner-action-item-count
  { owner: principal }
  { count: uint }
)

;; Track action items by report
(define-map report-action-items
  { report-id: uint, index: uint }
  { item-id: uint }
)

(define-map report-action-item-count
  { report-id: uint }
  { count: uint }
)

;; Template usage statistics
(define-map template-usage-stats
  { template-id: uint }
  { count: uint }
)

;; Private helper functions

(define-private (is-valid-priority (priority uint))
  (and (>= priority PRIORITY-LOW) (<= priority PRIORITY-CRITICAL))
)

(define-private (is-valid-template (template uint))
  (and (>= template TEMPLATE-SCOPE-REDUCTION) (<= template TEMPLATE-LESS-IS-MORE))
)

(define-private (is-valid-status (status uint))
  (and (>= status STATUS-ACTIVE) (<= status STATUS-CANCELLED))
)

(define-private (increment-template-stat (template uint))
  (let (
    (current-count (default-to u0 (get count (map-get? template-usage-stats { template-id: template }))))
  )
    (map-set template-usage-stats
      { template-id: template }
      { count: (+ current-count u1) }
    )
  )
)

(define-private (get-template-phrase (template-id uint))
  (if (is-eq template-id TEMPLATE-SCOPE-REDUCTION)
    (some u"Trim the fat - reduce scope to essentials")
    (if (is-eq template-id TEMPLATE-REALISTIC-GOALS)
      (some u"Set achievable milestones that you can actually reach")
      (if (is-eq template-id TEMPLATE-SIMPLIFY)
        (some u"Keep it simple, seriously - complexity kills projects")
        (if (is-eq template-id TEMPLATE-MVP-FOCUS)
          (some u"Build MVP first, everything else is a distraction")
          (if (is-eq template-id TEMPLATE-TIME-MANAGEMENT)
            (some u"Allocate time wisely - weekends are shorter than you think")
            (if (is-eq template-id TEMPLATE-STOP-FEATURE-CREEP)
              (some u"No more 'just one more feature' - learn to say no")
              (if (is-eq template-id TEMPLATE-BREAK-DOWN)
                (some u"Decompose into smaller tasks you can complete")
                (if (is-eq template-id TEMPLATE-LEARN-FIRST)
                  (some u"Research before coding - save yourself the refactor")
                  (if (is-eq template-id TEMPLATE-REALISTIC-TIMELINE)
                    (some u"Double your time estimates, then add some more")
                    (if (is-eq template-id TEMPLATE-DAILY-LIMIT)
                      (some u"Set daily scope boundaries and stick to them")
                      (if (is-eq template-id TEMPLATE-TECH-STACK)
                        (some u"Stick to known technologies - not the time to learn")
                        (if (is-eq template-id TEMPLATE-ACCOUNTABILITY)
                          (some u"Track progress honestly - denial doesn't ship code")
                          (if (is-eq template-id TEMPLATE-REST)
                            (some u"Take breaks, avoid burnout - rest is productive")
                            (if (is-eq template-id TEMPLATE-LESS-IS-MORE)
                              (some u"Do less, finish more - half done is better than not done")
                              none
                            )
                          )
                        )
                      )
                    )
                  )
                )
              )
            )
          )
        )
      )
    )
  )
)

;; Public functions

;; Create a new action item
(define-public (create-action-item
  (description (string-utf8 300))
  (template-id uint)
  (priority uint)
  (report-id uint)
  (notes (string-utf8 200))
)
  (let (
    (new-id (+ (var-get action-item-counter) u1))
    (caller tx-sender)
    (current-block stacks-block-height)
    (owner-count (default-to u0 (get count (map-get? owner-action-item-count { owner: caller }))))
    (report-count (default-to u0 (get count (map-get? report-action-item-count { report-id: report-id }))))
  )
    ;; Validation
    (asserts! (> (len description) u0) ERR-EMPTY-DESCRIPTION)
    (asserts! (is-valid-template template-id) ERR-INVALID-TEMPLATE)
    (asserts! (is-valid-priority priority) ERR-INVALID-PRIORITY)
    (asserts! (> report-id u0) ERR-INVALID-REPORT-ID)

    ;; Store action item
    (map-set action-items
      { item-id: new-id }
      {
        description: description,
        template-id: template-id,
        priority: priority,
        status: STATUS-ACTIVE,
        postmortem-report-id: report-id,
        owner: caller,
        created-at: current-block,
        completed-at: none,
        notes: notes
      }
    )

    ;; Track by owner
    (map-set owner-action-items
      { owner: caller, index: owner-count }
      { item-id: new-id }
    )
    (map-set owner-action-item-count
      { owner: caller }
      { count: (+ owner-count u1) }
    )

    ;; Track by report
    (map-set report-action-items
      { report-id: report-id, index: report-count }
      { item-id: new-id }
    )
    (map-set report-action-item-count
      { report-id: report-id }
      { count: (+ report-count u1) }
    )

    ;; Update statistics
    (increment-template-stat template-id)
    (var-set action-item-counter new-id)

    (ok new-id)
  )
)

;; Mark action item as completed
(define-public (mark-completed (item-id uint))
  (let (
    (item (unwrap! (map-get? action-items { item-id: item-id }) ERR-ACTION-ITEM-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender (get owner item)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status item) STATUS-ACTIVE) ERR-ALREADY-COMPLETED)

    (map-set action-items
      { item-id: item-id }
      (merge item {
        status: STATUS-COMPLETED,
        completed-at: (some stacks-block-height)
      })
    )
    (var-set total-completed-items (+ (var-get total-completed-items) u1))
    (ok true)
  )
)

;; Cancel an action item
(define-public (cancel-action-item (item-id uint))
  (let (
    (item (unwrap! (map-get? action-items { item-id: item-id }) ERR-ACTION-ITEM-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender (get owner item)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status item) STATUS-ACTIVE) ERR-ITEM-NOT-ACTIVE)

    (map-set action-items
      { item-id: item-id }
      (merge item { status: STATUS-CANCELLED })
    )
    (ok true)
  )
)

;; Update action item notes
(define-public (update-notes (item-id uint) (new-notes (string-utf8 200)))
  (let (
    (item (unwrap! (map-get? action-items { item-id: item-id }) ERR-ACTION-ITEM-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender (get owner item)) ERR-NOT-AUTHORIZED)

    (map-set action-items
      { item-id: item-id }
      (merge item { notes: new-notes })
    )
    (ok true)
  )
)

;; Update action item priority
(define-public (update-priority (item-id uint) (new-priority uint))
  (let (
    (item (unwrap! (map-get? action-items { item-id: item-id }) ERR-ACTION-ITEM-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender (get owner item)) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-priority new-priority) ERR-INVALID-PRIORITY)

    (map-set action-items
      { item-id: item-id }
      (merge item { priority: new-priority })
    )
    (ok true)
  )
)

;; Read-only functions

;; Get action item details
(define-read-only (get-action-item (item-id uint))
  (ok (map-get? action-items { item-id: item-id }))
)

;; Get creative phrasing for a template
(define-read-only (get-creative-phrasing (template-id uint))
  (ok (get-template-phrase template-id))
)

;; Get action item by owner and index
(define-read-only (get-owner-action-item (owner principal) (index uint))
  (match (map-get? owner-action-items { owner: owner, index: index })
    entry (get-action-item (get item-id entry))
    ERR-ACTION-ITEM-NOT-FOUND
  )
)

;; Get action item by report and index
(define-read-only (get-report-action-item (report-id uint) (index uint))
  (match (map-get? report-action-items { report-id: report-id, index: index })
    entry (get-action-item (get item-id entry))
    ERR-ACTION-ITEM-NOT-FOUND
  )
)

;; Get owner's total action item count
(define-read-only (get-owner-action-item-count (owner principal))
  (ok (default-to u0 (get count (map-get? owner-action-item-count { owner: owner }))))
)

;; Get report's total action item count
(define-read-only (get-report-action-item-count (report-id uint))
  (ok (default-to u0 (get count (map-get? report-action-item-count { report-id: report-id }))))
)

;; Get total number of action items
(define-read-only (get-total-action-items)
  (ok (var-get action-item-counter))
)

;; Get total completed action items
(define-read-only (get-total-completed-items)
  (ok (var-get total-completed-items))
)

;; Get template usage statistics
(define-read-only (get-template-stats (template-id uint))
  (ok (default-to u0 (get count (map-get? template-usage-stats { template-id: template-id }))))
)

;; Check if user owns an action item
(define-read-only (is-action-item-owner (item-id uint) (user principal))
  (match (map-get? action-items { item-id: item-id })
    item (ok (is-eq (get owner item) user))
    ERR-ACTION-ITEM-NOT-FOUND
  )
)

;; Get action item status
(define-read-only (get-action-item-status (item-id uint))
  (match (map-get? action-items { item-id: item-id })
    item (ok (get status item))
    ERR-ACTION-ITEM-NOT-FOUND
  )
)

;; Check if action item is completed
(define-read-only (is-action-item-completed (item-id uint))
  (match (map-get? action-items { item-id: item-id })
    item (ok (is-eq (get status item) STATUS-COMPLETED))
    ERR-ACTION-ITEM-NOT-FOUND
  )
)

;; title: retro-action-item-printer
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

