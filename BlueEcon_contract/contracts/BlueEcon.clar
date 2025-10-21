
;; title: BlueEcon
;; version: 1.0.0
;; summary: Maritime economy index tracking shipping rates, aquaculture, offshore energy, and ocean resource development
;; description: A comprehensive smart contract for managing and tracking maritime economy indicators

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-value (err u102))
(define-constant err-unauthorized (err u103))

;; data vars
(define-data-var shipping-rate-index uint u1000) ;; Base index at 1000
(define-data-var aquaculture-index uint u1000)
(define-data-var offshore-energy-index uint u1000)
(define-data-var ocean-resource-index uint u1000)
(define-data-var last-update-block uint u0)

;; data maps
;; Track historical data for each sector
(define-map shipping-history
    { block-height: uint }
    { rate: uint, timestamp: uint }
)

(define-map aquaculture-history
    { block-height: uint }
    { index: uint, timestamp: uint }
)

(define-map offshore-energy-history
    { block-height: uint }
    { index: uint, timestamp: uint }
)

(define-map ocean-resource-history
    { block-height: uint }
    { index: uint, timestamp: uint }
)

;; Map of authorized data providers
(define-map authorized-providers principal bool)

;; Track composite maritime economy index
(define-map composite-index-history
    { block-height: uint }
    {
        composite-value: uint,
        shipping: uint,
        aquaculture: uint,
        offshore-energy: uint,
        ocean-resources: uint,
        timestamp: uint
    }
)

;; public functions

;; Initialize contract owner as authorized provider
(map-set authorized-providers contract-owner true)

;; Add or remove authorized data providers
(define-public (set-authorized-provider (provider principal) (authorized bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-providers provider authorized))
    )
)

;; Update shipping rate index
(define-public (update-shipping-rate (new-rate uint))
    (begin
        (asserts! (is-authorized tx-sender) err-unauthorized)
        (asserts! (> new-rate u0) err-invalid-value)
        (var-set shipping-rate-index new-rate)
        (map-set shipping-history
            { block-height: block-height }
            { rate: new-rate, timestamp: burn-block-height }
        )
        (update-composite-index)
        (ok true)
    )
)

;; Update aquaculture index
(define-public (update-aquaculture-index (new-index uint))
    (begin
        (asserts! (is-authorized tx-sender) err-unauthorized)
        (asserts! (> new-index u0) err-invalid-value)
        (var-set aquaculture-index new-index)
        (map-set aquaculture-history
            { block-height: block-height }
            { index: new-index, timestamp: burn-block-height }
        )
        (update-composite-index)
        (ok true)
    )
)

;; Update offshore energy index
(define-public (update-offshore-energy-index (new-index uint))
    (begin
        (asserts! (is-authorized tx-sender) err-unauthorized)
        (asserts! (> new-index u0) err-invalid-value)
        (var-set offshore-energy-index new-index)
        (map-set offshore-energy-history
            { block-height: block-height }
            { index: new-index, timestamp: burn-block-height }
        )
        (update-composite-index)
        (ok true)
    )
)

;; Update ocean resource development index
(define-public (update-ocean-resource-index (new-index uint))
    (begin
        (asserts! (is-authorized tx-sender) err-unauthorized)
        (asserts! (> new-index u0) err-invalid-value)
        (var-set ocean-resource-index new-index)
        (map-set ocean-resource-history
            { block-height: block-height }
            { index: new-index, timestamp: burn-block-height }
        )
        (update-composite-index)
        (ok true)
    )
)

;; Batch update all indices
(define-public (update-all-indices (shipping uint) (aquaculture uint) (offshore uint) (ocean uint))
    (begin
        (asserts! (is-authorized tx-sender) err-unauthorized)
        (asserts! (and (> shipping u0) (> aquaculture u0) (> offshore u0) (> ocean u0)) err-invalid-value)
        (var-set shipping-rate-index shipping)
        (var-set aquaculture-index aquaculture)
        (var-set offshore-energy-index offshore)
        (var-set ocean-resource-index ocean)

        (map-set shipping-history
            { block-height: block-height }
            { rate: shipping, timestamp: burn-block-height }
        )
        (map-set aquaculture-history
            { block-height: block-height }
            { index: aquaculture, timestamp: burn-block-height }
        )
        (map-set offshore-energy-history
            { block-height: block-height }
            { index: offshore, timestamp: burn-block-height }
        )
        (map-set ocean-resource-history
            { block-height: block-height }
            { index: ocean, timestamp: burn-block-height }
        )

        (update-composite-index)
        (ok true)
    )
)

;; Internal function to update composite index
(define-private (update-composite-index)
    (let
        (
            (shipping (var-get shipping-rate-index))
            (aquaculture (var-get aquaculture-index))
            (offshore (var-get offshore-energy-index))
            (ocean (var-get ocean-resource-index))
            (composite (/ (+ shipping aquaculture offshore ocean) u4))
        )
        (var-set last-update-block block-height)
        (map-set composite-index-history
            { block-height: block-height }
            {
                composite-value: composite,
                shipping: shipping,
                aquaculture: aquaculture,
                offshore-energy: offshore,
                ocean-resources: ocean,
                timestamp: burn-block-height
            }
        )
        true
    )
)

;; read only functions

;; Check if a principal is authorized
(define-read-only (is-authorized (provider principal))
    (default-to false (map-get? authorized-providers provider))
)

;; Get current shipping rate index
(define-read-only (get-shipping-rate)
    (ok (var-get shipping-rate-index))
)

;; Get current aquaculture index
(define-read-only (get-aquaculture-index)
    (ok (var-get aquaculture-index))
)

;; Get current offshore energy index
(define-read-only (get-offshore-energy-index)
    (ok (var-get offshore-energy-index))
)

;; Get current ocean resource index
(define-read-only (get-ocean-resource-index)
    (ok (var-get ocean-resource-index))
)

;; Get all current indices
(define-read-only (get-all-indices)
    (ok {
        shipping-rate: (var-get shipping-rate-index),
        aquaculture: (var-get aquaculture-index),
        offshore-energy: (var-get offshore-energy-index),
        ocean-resources: (var-get ocean-resource-index),
        last-update: (var-get last-update-block)
    })
)

;; Calculate and return composite maritime economy index
(define-read-only (get-composite-index)
    (ok (/ (+
        (var-get shipping-rate-index)
        (var-get aquaculture-index)
        (var-get offshore-energy-index)
        (var-get ocean-resource-index)
    ) u4))
)

;; Get historical shipping data
(define-read-only (get-shipping-history (block-height-value uint))
    (ok (map-get? shipping-history { block-height: block-height-value }))
)

;; Get historical aquaculture data
(define-read-only (get-aquaculture-history (block-height-value uint))
    (ok (map-get? aquaculture-history { block-height: block-height-value }))
)

;; Get historical offshore energy data
(define-read-only (get-offshore-energy-history (block-height-value uint))
    (ok (map-get? offshore-energy-history { block-height: block-height-value }))
)

;; Get historical ocean resource data
(define-read-only (get-ocean-resource-history (block-height-value uint))
    (ok (map-get? ocean-resource-history { block-height: block-height-value }))
)

;; Get composite index history at specific block
(define-read-only (get-composite-history (block-height-value uint))
    (ok (map-get? composite-index-history { block-height: block-height-value }))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)
