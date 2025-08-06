;; Offender Supervision Scheduling Contract
;; Coordinates check-ins and monitoring for individuals on probation

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-INPUT (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))

;; Data Variables
(define-data-var next-appointment-id uint u1)

;; Data Maps
(define-map authorized-officers principal bool)
(define-map offenders
  uint
  {
    name: (string-ascii 100),
    officer-id: principal,
    status: (string-ascii 20),
    start-date: uint,
    end-date: uint
  }
)

(define-map appointments
  uint
  {
    offender-id: uint,
    officer-id: principal,
    scheduled-time: uint,
    location: (string-ascii 100),
    status: (string-ascii 20),
    notes: (string-ascii 500)
  }
)

(define-map attendance-records
  {offender-id: uint, appointment-id: uint}
  {
    attended: bool,
    check-in-time: (optional uint),
    violation-noted: bool,
    officer-notes: (string-ascii 500)
  }
)

;; Authorization Functions
(define-public (add-authorized-officer (officer principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-officers officer true))
  )
)

(define-public (remove-authorized-officer (officer principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-delete authorized-officers officer))
  )
)

(define-read-only (is-authorized-officer (officer principal))
  (default-to false (map-get? authorized-officers officer))
)

;; Offender Management
(define-public (register-offender
  (offender-id uint)
  (name (string-ascii 100))
  (officer-id principal)
  (start-date uint)
  (end-date uint)
)
  (begin
    (asserts! (is-authorized-officer tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> end-date start-date) ERR-INVALID-INPUT)
    (asserts! (is-none (map-get? offenders offender-id)) ERR-ALREADY-EXISTS)
    (ok (map-set offenders offender-id {
      name: name,
      officer-id: officer-id,
      status: "active",
      start-date: start-date,
      end-date: end-date
    }))
  )
)

(define-public (update-offender-status (offender-id uint) (new-status (string-ascii 20)))
  (let ((offender (unwrap! (map-get? offenders offender-id) ERR-NOT-FOUND)))
    (asserts! (is-authorized-officer tx-sender) ERR-NOT-AUTHORIZED)
    (ok (map-set offenders offender-id (merge offender {status: new-status})))
  )
)

;; Appointment Scheduling
(define-public (schedule-appointment
  (offender-id uint)
  (scheduled-time uint)
  (location (string-ascii 100))
)
  (let ((appointment-id (var-get next-appointment-id))
        (offender (unwrap! (map-get? offenders offender-id) ERR-NOT-FOUND)))
    (asserts! (is-authorized-officer tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> scheduled-time block-height) ERR-INVALID-INPUT)
    (map-set appointments appointment-id {
      offender-id: offender-id,
      officer-id: tx-sender,
      scheduled-time: scheduled-time,
      location: location,
      status: "scheduled",
      notes: ""
    })
    (var-set next-appointment-id (+ appointment-id u1))
    (ok appointment-id)
  )
)

(define-public (record-attendance
  (appointment-id uint)
  (offender-id uint)
  (attended bool)
  (violation-noted bool)
  (officer-notes (string-ascii 500))
)
  (let ((appointment (unwrap! (map-get? appointments appointment-id) ERR-NOT-FOUND)))
    (asserts! (is-authorized-officer tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get offender-id appointment) offender-id) ERR-INVALID-INPUT)
    (map-set attendance-records
      {offender-id: offender-id, appointment-id: appointment-id}
      {
        attended: attended,
        check-in-time: (if attended (some block-height) none),
        violation-noted: violation-noted,
        officer-notes: officer-notes
      }
    )
    (map-set appointments appointment-id (merge appointment {status: "completed"}))
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-offender (offender-id uint))
  (map-get? offenders offender-id)
)

(define-read-only (get-appointment (appointment-id uint))
  (map-get? appointments appointment-id)
)

(define-read-only (get-attendance-record (offender-id uint) (appointment-id uint))
  (map-get? attendance-records {offender-id: offender-id, appointment-id: appointment-id})
)

(define-read-only (get-next-appointment-id)
  (var-get next-appointment-id)
)
