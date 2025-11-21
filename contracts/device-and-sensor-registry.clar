;; title: device-and-sensor-registry
;; summary: Registry for IoT temperature loggers, gateways, and calibration data.

(define-constant ERR_UNAUTHORIZED u100)
(define-constant ERR_DEVICE_EXISTS u101)
(define-constant ERR_DEVICE_UNKNOWN u102)

(define-data-var registry-admin principal tx-sender)
(define-data-var next-device-id uint u1)

(define-map devices
  { id: uint }
  { owner: principal,
    manufacturer: (string-ascii 32),
    model: (string-ascii 32),
    serial-number: (string-ascii 32),
    public-key: (buff 33),
    calibration-hash: (optional (buff 32)),
    active: bool })

(define-map device-tags
  { device-id: uint, label: (string-ascii 32) }
  { value: (string-ascii 140) })

(define-private (is-admin (who principal))
  (is-eq who (var-get registry-admin)))

(define-private (only-admin)
  (if (is-admin tx-sender)
      (ok true)
      (err ERR_UNAUTHORIZED)))

(define-public (set-admin (new-admin principal))
  (begin
    (try! (only-admin))
    (var-set registry-admin new-admin)
    (ok true)))

(define-public (register-device
    (manufacturer (string-ascii 32))
    (model (string-ascii 32))
    (serial-number (string-ascii 32))
    (public-key (buff 33))
    (calibration-hash (optional (buff 32))))
  (let ((did (var-get next-device-id)))
    (if (is-some (map-get? devices { id: did }))
        (err ERR_DEVICE_EXISTS)
        (begin
          (map-set devices
            { id: did }
            { owner: tx-sender,
              manufacturer: manufacturer,
              model: model,
              serial-number: serial-number,
              public-key: public-key,
              calibration-hash: calibration-hash,
              active: true })
          (var-set next-device-id (+ did u1))
          (ok did)))))

(define-public (update-calibration
    (device-id uint)
    (new-calibration-hash (optional (buff 32))))
  (match (map-get? devices { id: device-id })
    device
    (if (not (is-eq (get owner device) tx-sender))
        (err ERR_UNAUTHORIZED)
        (begin
          (map-set devices
            { id: device-id }
            { owner: (get owner device),
              manufacturer: (get manufacturer device),
              model: (get model device),
              serial-number: (get serial-number device),
              public-key: (get public-key device),
              calibration-hash: new-calibration-hash,
              active: (get active device) })
          (ok true)))
    (err ERR_DEVICE_UNKNOWN)))

(define-public (set-device-active
    (device-id uint)
    (active bool))
  (begin
    (try! (only-admin))
    (match (map-get? devices { id: device-id })
      device
      (begin
        (map-set devices
          { id: device-id }
          { owner: (get owner device),
            manufacturer: (get manufacturer device),
            model: (get model device),
            serial-number: (get serial-number device),
            public-key: (get public-key device),
            calibration-hash: (get calibration-hash device),
            active: active })
        (ok true))
      (err ERR_DEVICE_UNKNOWN))))

(define-public (add-tag
    (device-id uint)
    (label (string-ascii 32))
    (value (string-ascii 140)))
  (match (map-get? devices { id: device-id })
    device
    (if (not (is-eq (get owner device) tx-sender))
        (err ERR_UNAUTHORIZED)
        (begin
          (map-set device-tags
            { device-id: device-id, label: label }
            { value: value })
          (ok true)))
    (err ERR_DEVICE_UNKNOWN)))

(define-read-only (get-device (device-id uint))
  (map-get? devices { id: device-id }))

(define-read-only (is-device-active (device-id uint))
  (match (map-get? devices { id: device-id })
    device (get active device)
    false))

(define-read-only (get-tag
    (device-id uint)
    (label (string-ascii 32)))
  (map-get? device-tags { device-id: device-id, label: label }))

