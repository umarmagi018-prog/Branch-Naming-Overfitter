;; merge-conflict-curator
;; Places exactly one marker in a file you forgot existed

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-marked (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-invalid-state (err u204))
(define-constant err-file-not-forgotten (err u205))

;; Data Variables
(define-data-var next-conflict-id uint u1)
(define-data-var total-conflicts uint u0)
(define-data-var total-resolved uint u0)
(define-data-var marker-prefix (string-ascii 50) "<<<<<<< CURATED-CONFLICT")

;; Data Maps
(define-map conflicts
  { conflict-id: uint }
  {
    file-path: (string-ascii 200),
    marker-position: uint,
    marker-text: (string-ascii 100),
    curator: principal,
    created-at: uint,
    resolved-at: (optional uint),
    status: (string-ascii 20),
    priority: uint
  }
)

(define-map forgotten-files
  { file-hash: (buff 32) }
  {
    file-path: (string-ascii 200),
    last-modified: uint,
    forgotten-since: uint,
    discovery-count: uint,
    is-forgotten: bool
  }
)

(define-map curator-assignments
  { curator: principal }
  {
    assigned-conflicts: uint,
    resolved-conflicts: uint,
    reputation-score: uint
  }
)

(define-map conflict-resolution-history
  { conflict-id: uint }
  {
    resolver: principal,
    resolution-notes: (string-ascii 200),
    resolution-time: uint
  }
)

;; Private Functions

(define-private (is-file-forgotten (last-modified uint) (current-height uint))
  (>= (- current-height last-modified) u100)
)

(define-private (calculate-priority (forgotten-duration uint))
  (if (> forgotten-duration u5000)
    u3
    (if (> forgotten-duration u2000)
      u2
      u1
    )
  )
)

(define-private (increment-curator-stats (curator principal) (is-resolved bool))
  (let
    (
      (current-stats (default-to
        { assigned-conflicts: u0, resolved-conflicts: u0, reputation-score: u0 }
        (map-get? curator-assignments { curator: curator })
      ))
    )
    (map-set curator-assignments
      { curator: curator }
      {
        assigned-conflicts: (+ (get assigned-conflicts current-stats) u1),
        resolved-conflicts: (if is-resolved
          (+ (get resolved-conflicts current-stats) u1)
          (get resolved-conflicts current-stats)
        ),
        reputation-score: (if is-resolved
          (+ (get reputation-score current-stats) u10)
          (get reputation-score current-stats)
        )
      }
    )
  )
)

;; Public Functions

(define-public (discover-file
    (file-path (string-ascii 200))
    (file-hash (buff 32))
    (last-modified uint)
  )
  (let
    (
      (forgotten-duration (- stacks-block-height last-modified))
      (is-forgotten (is-file-forgotten last-modified stacks-block-height))
    )
    (asserts! is-forgotten err-file-not-forgotten)
    
    (map-set forgotten-files
      { file-hash: file-hash }
      {
        file-path: file-path,
        last-modified: last-modified,
        forgotten-since: stacks-block-height,
        discovery-count: u1,
        is-forgotten: true
      }
    )
    
    (ok file-hash)
  )
)

(define-public (place-marker
    (file-path (string-ascii 200))
    (file-hash (buff 32))
    (marker-position uint)
    (marker-text (string-ascii 100))
  )
  (let
    (
      (conflict-id (var-get next-conflict-id))
      (file-info (unwrap! (map-get? forgotten-files { file-hash: file-hash }) err-not-found))
      (forgotten-duration (- stacks-block-height (get forgotten-since file-info)))
      (priority (calculate-priority forgotten-duration))
    )
    (asserts! (get is-forgotten file-info) err-file-not-forgotten)
    
    (map-set conflicts
      { conflict-id: conflict-id }
      {
        file-path: file-path,
        marker-position: marker-position,
        marker-text: marker-text,
        curator: tx-sender,
        created-at: stacks-block-height,
        resolved-at: none,
        status: "pending",
        priority: priority
      }
    )
    
    (increment-curator-stats tx-sender false)
    (var-set next-conflict-id (+ conflict-id u1))
    (var-set total-conflicts (+ (var-get total-conflicts) u1))
    
    (ok conflict-id)
  )
)

(define-public (resolve-conflict
    (conflict-id uint)
    (resolution-notes (string-ascii 200))
  )
  (let
    (
      (conflict (unwrap! (map-get? conflicts { conflict-id: conflict-id }) err-not-found))
    )
    (asserts! (is-eq (get status conflict) "pending") err-invalid-state)
    
    (map-set conflicts
      { conflict-id: conflict-id }
      (merge conflict {
        resolved-at: (some stacks-block-height),
        status: "resolved"
      })
    )
    
    (map-set conflict-resolution-history
      { conflict-id: conflict-id }
      {
        resolver: tx-sender,
        resolution-notes: resolution-notes,
        resolution-time: stacks-block-height
      }
    )
    
    (increment-curator-stats (get curator conflict) true)
    (var-set total-resolved (+ (var-get total-resolved) u1))
    
    (ok true)
  )
)

(define-public (assign-curator (conflict-id uint) (new-curator principal))
  (let
    (
      (conflict (unwrap! (map-get? conflicts { conflict-id: conflict-id }) err-not-found))
    )
    (asserts! (is-eq (get curator conflict) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status conflict) "pending") err-invalid-state)
    
    (map-set conflicts
      { conflict-id: conflict-id }
      (merge conflict { curator: new-curator })
    )
    
    (ok true)
  )
)

(define-public (update-marker-text (conflict-id uint) (new-marker (string-ascii 100)))
  (let
    (
      (conflict (unwrap! (map-get? conflicts { conflict-id: conflict-id }) err-not-found))
    )
    (asserts! (is-eq (get curator conflict) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status conflict) "pending") err-invalid-state)
    
    (map-set conflicts
      { conflict-id: conflict-id }
      (merge conflict { marker-text: new-marker })
    )
    
    (ok true)
  )
)

;; Read-Only Functions

(define-read-only (get-conflict-status (conflict-id uint))
  (ok (map-get? conflicts { conflict-id: conflict-id }))
)

(define-read-only (get-curator (conflict-id uint))
  (let
    (
      (conflict (unwrap! (map-get? conflicts { conflict-id: conflict-id }) err-not-found))
    )
    (ok (get curator conflict))
  )
)

(define-read-only (list-forgotten-files (file-hash (buff 32)))
  (ok (map-get? forgotten-files { file-hash: file-hash }))
)

(define-read-only (get-curator-stats (curator principal))
  (ok (map-get? curator-assignments { curator: curator }))
)

(define-read-only (get-resolution-history (conflict-id uint))
  (ok (map-get? conflict-resolution-history { conflict-id: conflict-id }))
)

(define-read-only (get-total-conflicts)
  (ok (var-get total-conflicts))
)

(define-read-only (get-total-resolved)
  (ok (var-get total-resolved))
)

(define-read-only (get-marker-prefix)
  (ok (var-get marker-prefix))
)

;; title: merge-conflict-curator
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

