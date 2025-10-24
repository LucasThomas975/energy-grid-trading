;; Energy Marketplace Contract
;; Connects energy producers with consumers in local microgrids
;; Implements dynamic pricing, smart meter integration, and real-time settlement

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-insufficient-energy (err u103))
(define-constant err-invalid-price (err u104))
(define-constant err-already-exists (err u105))
(define-constant err-inactive-listing (err u106))
(define-constant err-insufficient-funds (err u107))

;; Data Variables
(define-data-var listing-nonce uint u0)
(define-data-var order-nonce uint u0)
(define-data-var base-price uint u100) ;; Base price per kWh in micro-STX

;; Data Maps
(define-map energy-listings
  uint
  {
    producer: principal,
    energy-amount: uint,  ;; in watt-hours
    price-per-kwh: uint,  ;; in micro-STX
    location-zone: uint,
    renewable-type: (string-ascii 20),
    active: bool,
    created-at: uint,
    expires-at: uint
  }
)

(define-map energy-orders
  uint
  {
    buyer: principal,
    seller: principal,
    energy-amount: uint,
    total-price: uint,
    settled: bool,
    created-at: uint
  }
)

(define-map producer-stats
  principal
  {
    total-energy-sold: uint,
    total-revenue: uint,
    active-listings: uint,
    rating: uint  ;; out of 100
  }
)

(define-map consumer-stats
  principal
  {
    total-energy-bought: uint,
    total-spent: uint,
    completed-orders: uint
  }
)

(define-map price-zones
  uint
  {
    zone-multiplier: uint,  ;; percentage multiplier (100 = 1x)
    supply: uint,
    demand: uint
  }
)

;; Read-only functions
(define-read-only (get-listing (listing-id uint))
  (map-get? energy-listings listing-id)
)

(define-read-only (get-order (order-id uint))
  (map-get? energy-orders order-id)
)

(define-read-only (get-producer-stats (producer principal))
  (map-get? producer-stats producer)
)

(define-read-only (get-consumer-stats (consumer principal))
  (map-get? consumer-stats consumer)
)

(define-read-only (get-zone-info (zone-id uint))
  (map-get? price-zones zone-id)
)

(define-read-only (calculate-dynamic-price (zone-id uint) (base-price-kwh uint))
  (let
    (
      (zone-info (unwrap! (map-get? price-zones zone-id) base-price-kwh))
      (supply (get supply zone-info))
      (demand (get demand zone-info))
      (multiplier (get zone-multiplier zone-info))
    )
    (if (> demand supply)
      ;; High demand: increase price
      (/ (* base-price-kwh (* multiplier (+ u100 (/ (* (- demand supply) u100) supply)))) u10000)
      ;; High supply: decrease price
      (/ (* base-price-kwh (* multiplier (- u100 (/ (* (- supply demand) u50) supply)))) u10000)
    )
  )
)

(define-read-only (get-current-listing-id)
  (var-get listing-nonce)
)

(define-read-only (get-current-order-id)
  (var-get order-nonce)
)

;; Public functions
(define-public (initialize-zone (zone-id uint) (multiplier uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set price-zones zone-id {
      zone-multiplier: multiplier,
      supply: u0,
      demand: u0
    }))
  )
)

(define-public (create-listing (energy-amount uint) (price-per-kwh uint) (zone-id uint) (renewable-type (string-ascii 20)) (duration uint))
  (let
    (
      (listing-id (+ (var-get listing-nonce) u1))
      (current-block burn-block-height)
    )
    (asserts! (> energy-amount u0) err-insufficient-energy)
    (asserts! (> price-per-kwh u0) err-invalid-price)
    
    (map-set energy-listings listing-id {
      producer: tx-sender,
      energy-amount: energy-amount,
      price-per-kwh: price-per-kwh,
      location-zone: zone-id,
      renewable-type: renewable-type,
      active: true,
      created-at: current-block,
      expires-at: (+ current-block duration)
    })
    
    ;; Update producer stats
    (match (map-get? producer-stats tx-sender)
      stats (map-set producer-stats tx-sender (merge stats {
        active-listings: (+ (get active-listings stats) u1)
      }))
      (map-set producer-stats tx-sender {
        total-energy-sold: u0,
        total-revenue: u0,
        active-listings: u1,
        rating: u80
      })
    )
    
    ;; Update zone supply
    (match (map-get? price-zones zone-id)
      zone-info (map-set price-zones zone-id (merge zone-info {
        supply: (+ (get supply zone-info) energy-amount)
      }))
      true
    )
    
    (var-set listing-nonce listing-id)
    (ok listing-id)
  )
)

(define-public (cancel-listing (listing-id uint))
  (let
    (
      (listing (unwrap! (map-get? energy-listings listing-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get producer listing)) err-unauthorized)
    (asserts! (get active listing) err-inactive-listing)
    
    (map-set energy-listings listing-id (merge listing { active: false }))
    
    ;; Update producer stats
    (match (map-get? producer-stats tx-sender)
      stats (map-set producer-stats tx-sender (merge stats {
        active-listings: (- (get active-listings stats) u1)
      }))
      true
    )
    
    (ok true)
  )
)

(define-public (purchase-energy (listing-id uint) (energy-amount uint))
  (let
    (
      (listing (unwrap! (map-get? energy-listings listing-id) err-not-found))
      (order-id (+ (var-get order-nonce) u1))
      (total-cost (/ (* energy-amount (get price-per-kwh listing)) u1000))
    )
    (asserts! (get active listing) err-inactive-listing)
    (asserts! (< burn-block-height (get expires-at listing)) err-inactive-listing)
    (asserts! (>= (get energy-amount listing) energy-amount) err-insufficient-energy)
    
    ;; Transfer payment
    (try! (stx-transfer? total-cost tx-sender (get producer listing)))
    
    ;; Update listing
    (let
      (
        (remaining-energy (- (get energy-amount listing) energy-amount))
      )
      (if (is-eq remaining-energy u0)
        (map-set energy-listings listing-id (merge listing {
          energy-amount: u0,
          active: false
        }))
        (map-set energy-listings listing-id (merge listing {
          energy-amount: remaining-energy
        }))
      )
    )
    
    ;; Create order
    (map-set energy-orders order-id {
      buyer: tx-sender,
      seller: (get producer listing),
      energy-amount: energy-amount,
      total-price: total-cost,
      settled: true,
      created-at: burn-block-height
    })
    
    ;; Update consumer stats
    (match (map-get? consumer-stats tx-sender)
      stats (map-set consumer-stats tx-sender {
        total-energy-bought: (+ (get total-energy-bought stats) energy-amount),
        total-spent: (+ (get total-spent stats) total-cost),
        completed-orders: (+ (get completed-orders stats) u1)
      })
      (map-set consumer-stats tx-sender {
        total-energy-bought: energy-amount,
        total-spent: total-cost,
        completed-orders: u1
      })
    )
    
    ;; Update producer stats
    (match (map-get? producer-stats (get producer listing))
      stats (map-set producer-stats (get producer listing) {
        total-energy-sold: (+ (get total-energy-sold stats) energy-amount),
        total-revenue: (+ (get total-revenue stats) total-cost),
        active-listings: (get active-listings stats),
        rating: (get rating stats)
      })
      true
    )
    
    (var-set order-nonce order-id)
    (ok order-id)
  )
)

(define-public (update-zone-demand (zone-id uint) (demand-change int))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? price-zones zone-id)
      zone-info 
        (ok (map-set price-zones zone-id (merge zone-info {
          demand: (if (> demand-change 0)
            (+ (get demand zone-info) (to-uint demand-change))
            (if (> (get demand zone-info) (to-uint (* demand-change -1)))
              (- (get demand zone-info) (to-uint (* demand-change -1)))
              u0
            )
          )
        })))
      err-not-found
    )
  )
)

(define-public (update-base-price (new-price uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-price u0) err-invalid-price)
    (ok (var-set base-price new-price))
  )
)

;; title: energy-marketplace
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

