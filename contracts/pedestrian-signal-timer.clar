;; Municipal Crosswalk Pedestrian Signal Timing Contract
;; Calculate crossing times, adjust signal timing, accommodate mobility needs, 
;; ensure adequate clearance, and improve pedestrian safety

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-unauthorized (err u104))

;; Walking speeds in feet per second (multiplied by 10 for precision)
(define-constant standard-walking-speed u35) ;; 3.5 ft/s
(define-constant reduced-walking-speed u28) ;; 2.8 ft/s for mobility accommodation

;; Data Variables
(define-data-var crosswalk-counter uint u0)
(define-data-var total-incidents uint u0)
(define-data-var authorized-engineers (list 10 principal) (list))

;; Data Maps

;; Main crosswalk registry
(define-map crosswalks
  { crosswalk-id: uint }
  {
    location: (string-ascii 100),
    crossing-distance: uint,  ;; in feet
    lane-count: uint,
    base-signal-timing: uint, ;; in seconds
    mobility-accommodation: bool,
    extended-timing: uint,    ;; additional seconds for mobility needs
    registered-by: principal,
    registered-at: uint,
    last-updated: uint,
    active: bool
  }
)

;; Signal timing history
(define-map timing-adjustments
  { crosswalk-id: uint, adjustment-id: uint }
  {
    previous-timing: uint,
    new-timing: uint,
    reason: (string-ascii 200),
    adjusted-by: principal,
    adjusted-at: uint
  }
)

;; Safety metrics
(define-map safety-metrics
  { crosswalk-id: uint }
  {
    incident-count: uint,
    pedestrian-volume: uint,  ;; daily average
    compliance-score: uint,   ;; 0-100
    last-incident: uint,
    last-assessment: uint
  }
)

;; Incident records
(define-map incidents
  { incident-id: uint }
  {
    crosswalk-id: uint,
    incident-type: (string-ascii 50),
    severity: uint,  ;; 1-5
    description: (string-ascii 200),
    reported-by: principal,
    reported-at: uint
  }
)

(define-data-var incident-counter uint u0)
(define-data-var adjustment-counter uint u0)

;; Authorization functions

(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (is-authorized-engineer)
  (or 
    (is-contract-owner)
    (is-some (index-of (var-get authorized-engineers) tx-sender))
  )
)

(define-public (add-engineer (engineer principal))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-none (index-of (var-get authorized-engineers) engineer)) err-already-exists)
    (var-set authorized-engineers (unwrap-panic (as-max-len? (append (var-get authorized-engineers) engineer) u10)))
    (ok true)
  )
)

(define-public (remove-engineer (engineer principal))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (var-set authorized-engineers (filter is-not-engineer (var-get authorized-engineers)))
    (ok true)
  )
)

(define-private (is-not-engineer (engineer principal))
  (not (is-eq engineer tx-sender))
)

;; Core crosswalk management functions

(define-public (register-crosswalk 
  (location (string-ascii 100))
  (crossing-distance uint)
  (lane-count uint)
  (base-signal-timing uint)
  (mobility-accommodation bool)
  (extended-timing uint))
  (let
    (
      (crosswalk-id (+ (var-get crosswalk-counter) u1))
    )
    (asserts! (is-authorized-engineer) err-unauthorized)
    (asserts! (> crossing-distance u0) err-invalid-input)
    (asserts! (> lane-count u0) err-invalid-input)
    (asserts! (> base-signal-timing u0) err-invalid-input)
    
    (map-set crosswalks
      { crosswalk-id: crosswalk-id }
      {
        location: location,
        crossing-distance: crossing-distance,
        lane-count: lane-count,
        base-signal-timing: base-signal-timing,
        mobility-accommodation: mobility-accommodation,
        extended-timing: extended-timing,
        registered-by: tx-sender,
        registered-at: block-height,
        last-updated: block-height,
        active: true
      }
    )
    
    ;; Initialize safety metrics
    (map-set safety-metrics
      { crosswalk-id: crosswalk-id }
      {
        incident-count: u0,
        pedestrian-volume: u0,
        compliance-score: u100,
        last-incident: u0,
        last-assessment: block-height
      }
    )
    
    (var-set crosswalk-counter crosswalk-id)
    (ok crosswalk-id)
  )
)

(define-public (update-signal-timing (crosswalk-id uint) (new-timing uint) (reason (string-ascii 200)))
  (let
    (
      (crosswalk (unwrap! (map-get? crosswalks { crosswalk-id: crosswalk-id }) err-not-found))
      (adjustment-id (+ (var-get adjustment-counter) u1))
    )
    (asserts! (is-authorized-engineer) err-unauthorized)
    (asserts! (> new-timing u0) err-invalid-input)
    
    ;; Record timing adjustment
    (map-set timing-adjustments
      { crosswalk-id: crosswalk-id, adjustment-id: adjustment-id }
      {
        previous-timing: (get base-signal-timing crosswalk),
        new-timing: new-timing,
        reason: reason,
        adjusted-by: tx-sender,
        adjusted-at: block-height
      }
    )
    
    ;; Update crosswalk
    (map-set crosswalks
      { crosswalk-id: crosswalk-id }
      (merge crosswalk {
        base-signal-timing: new-timing,
        last-updated: block-height
      })
    )
    
    (var-set adjustment-counter adjustment-id)
    (ok true)
  )
)

(define-public (enable-mobility-accommodation (crosswalk-id uint) (extended-timing uint))
  (let
    (
      (crosswalk (unwrap! (map-get? crosswalks { crosswalk-id: crosswalk-id }) err-not-found))
    )
    (asserts! (is-authorized-engineer) err-unauthorized)
    (asserts! (> extended-timing u0) err-invalid-input)
    
    (map-set crosswalks
      { crosswalk-id: crosswalk-id }
      (merge crosswalk {
        mobility-accommodation: true,
        extended-timing: extended-timing,
        last-updated: block-height
      })
    )
    (ok true)
  )
)

(define-public (disable-mobility-accommodation (crosswalk-id uint))
  (let
    (
      (crosswalk (unwrap! (map-get? crosswalks { crosswalk-id: crosswalk-id }) err-not-found))
    )
    (asserts! (is-authorized-engineer) err-unauthorized)
    
    (map-set crosswalks
      { crosswalk-id: crosswalk-id }
      (merge crosswalk {
        mobility-accommodation: false,
        extended-timing: u0,
        last-updated: block-height
      })
    )
    (ok true)
  )
)

;; Calculation functions

(define-read-only (calculate-minimum-crossing-time (crosswalk-id uint))
  (let
    (
      (crosswalk (unwrap! (map-get? crosswalks { crosswalk-id: crosswalk-id }) err-not-found))
      (distance (get crossing-distance crosswalk))
      (walking-speed (if (get mobility-accommodation crosswalk) 
                         reduced-walking-speed 
                         standard-walking-speed))
      ;; Calculate: (distance * 10) / walking-speed
      (crossing-time (/ (* distance u10) walking-speed))
    )
    (ok crossing-time)
  )
)

(define-read-only (calculate-clearance-interval (crosswalk-id uint))
  (let
    (
      (crosswalk (unwrap! (map-get? crosswalks { crosswalk-id: crosswalk-id }) err-not-found))
      (lane-count (get lane-count crosswalk))
      ;; Clearance: 1 second per lane + 2 seconds buffer
      (clearance (+ lane-count u2))
    )
    (ok clearance)
  )
)

(define-read-only (calculate-total-signal-time (crosswalk-id uint))
  (let
    (
      (crosswalk (unwrap! (map-get? crosswalks { crosswalk-id: crosswalk-id }) err-not-found))
      (base-timing (get base-signal-timing crosswalk))
      (extended (if (get mobility-accommodation crosswalk) (get extended-timing crosswalk) u0))
      (total (+ base-timing extended))
    )
    (ok total)
  )
)

(define-read-only (assess-timing-adequacy (crosswalk-id uint))
  (let
    (
      (minimum-time (unwrap! (calculate-minimum-crossing-time crosswalk-id) err-not-found))
      (clearance (unwrap! (calculate-clearance-interval crosswalk-id) err-not-found))
      (total-signal (unwrap! (calculate-total-signal-time crosswalk-id) err-not-found))
      (required-time (+ minimum-time clearance))
      (adequate (>= total-signal required-time))
    )
    (ok { 
      adequate: adequate,
      current-timing: total-signal,
      required-timing: required-time,
      difference: (if adequate (- total-signal required-time) (- required-time total-signal))
    })
  )
)

;; Safety and incident management

(define-public (record-pedestrian-incident 
  (crosswalk-id uint)
  (incident-type (string-ascii 50))
  (severity uint)
  (description (string-ascii 200)))
  (let
    (
      (incident-id (+ (var-get incident-counter) u1))
      (crosswalk (unwrap! (map-get? crosswalks { crosswalk-id: crosswalk-id }) err-not-found))
      (metrics (unwrap! (map-get? safety-metrics { crosswalk-id: crosswalk-id }) err-not-found))
    )
    (asserts! (is-authorized-engineer) err-unauthorized)
    (asserts! (and (>= severity u1) (<= severity u5)) err-invalid-input)
    
    ;; Record incident
    (map-set incidents
      { incident-id: incident-id }
      {
        crosswalk-id: crosswalk-id,
        incident-type: incident-type,
        severity: severity,
        description: description,
        reported-by: tx-sender,
        reported-at: block-height
      }
    )
    
    ;; Update safety metrics
    (map-set safety-metrics
      { crosswalk-id: crosswalk-id }
      (merge metrics {
        incident-count: (+ (get incident-count metrics) u1),
        last-incident: block-height,
        compliance-score: (if (> (get compliance-score metrics) u10) 
                              (- (get compliance-score metrics) u10) 
                              u0)
      })
    )
    
    (var-set incident-counter incident-id)
    (var-set total-incidents (+ (var-get total-incidents) u1))
    (ok incident-id)
  )
)

(define-public (update-pedestrian-volume (crosswalk-id uint) (daily-volume uint))
  (let
    (
      (metrics (unwrap! (map-get? safety-metrics { crosswalk-id: crosswalk-id }) err-not-found))
    )
    (asserts! (is-authorized-engineer) err-unauthorized)
    
    (map-set safety-metrics
      { crosswalk-id: crosswalk-id }
      (merge metrics {
        pedestrian-volume: daily-volume
      })
    )
    (ok true)
  )
)

(define-public (update-compliance-score (crosswalk-id uint) (new-score uint))
  (let
    (
      (metrics (unwrap! (map-get? safety-metrics { crosswalk-id: crosswalk-id }) err-not-found))
    )
    (asserts! (is-authorized-engineer) err-unauthorized)
    (asserts! (<= new-score u100) err-invalid-input)
    
    (map-set safety-metrics
      { crosswalk-id: crosswalk-id }
      (merge metrics {
        compliance-score: new-score,
        last-assessment: block-height
      })
    )
    (ok true)
  )
)

;; Query functions

(define-read-only (get-crosswalk-details (crosswalk-id uint))
  (ok (unwrap! (map-get? crosswalks { crosswalk-id: crosswalk-id }) err-not-found))
)

(define-read-only (get-safety-metrics (crosswalk-id uint))
  (ok (unwrap! (map-get? safety-metrics { crosswalk-id: crosswalk-id }) err-not-found))
)

(define-read-only (get-incident-details (incident-id uint))
  (ok (unwrap! (map-get? incidents { incident-id: incident-id }) err-not-found))
)

(define-read-only (get-timing-adjustment (crosswalk-id uint) (adjustment-id uint))
  (ok (unwrap! (map-get? timing-adjustments { crosswalk-id: crosswalk-id, adjustment-id: adjustment-id }) err-not-found))
)

(define-read-only (get-total-crosswalks)
  (ok (var-get crosswalk-counter))
)

(define-read-only (get-total-incidents)
  (ok (var-get total-incidents))
)

(define-read-only (is-engineer-authorized (engineer principal))
  (ok (or 
    (is-eq engineer contract-owner)
    (is-some (index-of (var-get authorized-engineers) engineer))
  ))
)

;; Administrative functions

(define-public (deactivate-crosswalk (crosswalk-id uint))
  (let
    (
      (crosswalk (unwrap! (map-get? crosswalks { crosswalk-id: crosswalk-id }) err-not-found))
    )
    (asserts! (is-authorized-engineer) err-unauthorized)
    
    (map-set crosswalks
      { crosswalk-id: crosswalk-id }
      (merge crosswalk { active: false, last-updated: block-height })
    )
    (ok true)
  )
)

(define-public (reactivate-crosswalk (crosswalk-id uint))
  (let
    (
      (crosswalk (unwrap! (map-get? crosswalks { crosswalk-id: crosswalk-id }) err-not-found))
    )
    (asserts! (is-authorized-engineer) err-unauthorized)
    
    (map-set crosswalks
      { crosswalk-id: crosswalk-id }
      (merge crosswalk { active: true, last-updated: block-height })
    )
    (ok true)
  )
)


;; title: pedestrian-signal-timer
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

