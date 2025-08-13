;; Gradua - Academic Graduation Management Smart Contract
;; Manages student graduations, degrees, and academic credentials

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Error codes
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-EXISTS (err u102))
(define-constant ERR-UNAUTHORIZED (err u103))
(define-constant ERR-INVALID-DEGREE (err u104))
(define-constant ERR-STUDENT-NOT-ENROLLED (err u105))

;; Data variables
(define-data-var next-student-id uint u1)
(define-data-var next-degree-id uint u1)

;; Data maps
(define-map students
  { student-id: uint }
  {
    wallet: principal,
    name: (string-ascii 50),
    enrolled: bool,
    graduation-date: (optional uint),
    degree-id: (optional uint)
  }
)

(define-map degrees
  { degree-id: uint }
  {
    name: (string-ascii 100),
    institution: (string-ascii 100),
    requirements-met: bool,
    issued-by: principal
  }
)

(define-map student-by-wallet
  { wallet: principal }
  { student-id: uint }
)

(define-map graduation-certificates
  { student-id: uint, degree-id: uint }
  {
    graduation-date: uint,
    gpa: uint,
    honors: (optional (string-ascii 20)),
    verified: bool
  }
)

;; Read-only functions
(define-read-only (get-contract-owner)
  CONTRACT-OWNER
)

(define-read-only (get-student (student-id uint))
  (map-get? students { student-id: student-id })
)

(define-read-only (get-degree (degree-id uint))
  (map-get? degrees { degree-id: degree-id })
)

(define-read-only (get-student-by-wallet (wallet principal))
  (match (map-get? student-by-wallet { wallet: wallet })
    entry (get-student (get student-id entry))
    none
  )
)

(define-read-only (get-graduation-certificate (student-id uint) (degree-id uint))
  (map-get? graduation-certificates { student-id: student-id, degree-id: degree-id })
)

(define-read-only (is-student-graduated (student-id uint))
  (match (get-student student-id)
    student (is-some (get graduation-date student))
    false
  )
)

(define-read-only (get-next-student-id)
  (var-get next-student-id)
)

(define-read-only (get-next-degree-id)
  (var-get next-degree-id)
)

;; Public functions
(define-public (enroll-student (name (string-ascii 50)) (wallet principal))
  (let
    (
      (current-id (var-get next-student-id))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (asserts! (is-none (map-get? student-by-wallet { wallet: wallet })) ERR-ALREADY-EXISTS)
    
    (map-set students
      { student-id: current-id }
      {
        wallet: wallet,
        name: name,
        enrolled: true,
        graduation-date: none,
        degree-id: none
      }
    )
    
    (map-set student-by-wallet
      { wallet: wallet }
      { student-id: current-id }
    )
    
    (var-set next-student-id (+ current-id u1))
    (ok current-id)
  )
)

(define-public (create-degree (name (string-ascii 100)) (institution (string-ascii 100)))
  (let
    (
      (current-id (var-get next-degree-id))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    
    (map-set degrees
      { degree-id: current-id }
      {
        name: name,
        institution: institution,
        requirements-met: false,
        issued-by: tx-sender
      }
    )
    
    (var-set next-degree-id (+ current-id u1))
    (ok current-id)
  )
)

(define-public (graduate-student (student-id uint) (degree-id uint) (gpa uint) (honors (optional (string-ascii 20))))
  (let
    (
      (student (unwrap! (get-student student-id) ERR-NOT-FOUND))
      (degree (unwrap! (get-degree degree-id) ERR-NOT-FOUND))
      (graduation-date stacks-block-height)
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (asserts! (get enrolled student) ERR-STUDENT-NOT-ENROLLED)
    (asserts! (is-none (get graduation-date student)) ERR-ALREADY-EXISTS)
    
    ;; Update student record
    (map-set students
      { student-id: student-id }
      (merge student {
        graduation-date: (some graduation-date),
        degree-id: (some degree-id)
      })
    )
    
    ;; Create graduation certificate
    (map-set graduation-certificates
      { student-id: student-id, degree-id: degree-id }
      {
        graduation-date: graduation-date,
        gpa: gpa,
        honors: honors,
        verified: true
      }
    )
    
    (ok true)
  )
)

(define-public (verify-certificate (student-id uint) (degree-id uint))
  (let
    (
      (certificate (unwrap! (get-graduation-certificate student-id degree-id) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    
    (map-set graduation-certificates
      { student-id: student-id, degree-id: degree-id }
      (merge certificate { verified: true })
    )
    
    (ok true)
  )
)

(define-public (update-degree-requirements (degree-id uint) (requirements-met bool))
  (let
    (
      (degree (unwrap! (get-degree degree-id) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    
    (map-set degrees
      { degree-id: degree-id }
      (merge degree { requirements-met: requirements-met })
    )
    
    (ok true)
  )
)

(define-public (transfer-ownership (new-owner principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    ;; Note: In a production contract, you might want to implement a two-step ownership transfer
    (ok true)
  )
)