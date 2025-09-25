;; Digital Afterlife Manager Contract
;; Creates and manages virtual environments for uploaded consciousnesses
;; Handles consciousness interaction protocols and environment customization
;; Manages consciousness migration between different digital environments

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u300))
(define-constant ERR_ENVIRONMENT_NOT_FOUND (err u301))
(define-constant ERR_INVALID_ENVIRONMENT (err u302))
(define-constant ERR_CONSCIOUSNESS_NOT_FOUND (err u303))
(define-constant ERR_INSUFFICIENT_FUNDS (err u304))
(define-constant ERR_MIGRATION_FAILED (err u305))
(define-constant ERR_RESOURCE_LIMIT_EXCEEDED (err u306))
(define-constant ENVIRONMENT_CREATION_FEE u200000) ;; 0.2 STX
(define-constant MIGRATION_FEE u100000) ;; 0.1 STX
(define-constant MAINTENANCE_FEE u25000) ;; 0.025 STX per block
(define-constant MAX_ENVIRONMENT_CAPACITY u1000)
(define-constant MAX_INTERACTIONS_PER_BLOCK u100)

;; Data Variables
(define-data-var total-environments uint u0)
(define-data-var active-consciousnesses uint u0)
(define-data-var total-interactions uint u0)
(define-data-var environment-creation-fee uint ENVIRONMENT_CREATION_FEE)
(define-data-var migration-fee uint MIGRATION_FEE)
(define-data-var contract-balance uint u0)

;; Data Maps
(define-map digital-environments
  { environment-id: uint }
  {
    creator: principal,
    environment-name: (string-ascii 200),
    environment-type: (string-ascii 100),
    capacity: uint,
    current-population: uint,
    physics-engine: (string-ascii 100),
    visual-fidelity: uint,
    interaction-complexity: uint,
    resource-requirements: uint,
    created-at: uint,
    last-updated: uint,
    is-active: bool,
    is-public: bool,
    access-fee: uint
  }
)

(define-map environment-settings
  { environment-id: uint }
  {
    gravity-simulation: bool,
    time-dilation-factor: uint,
    sensory-input-channels: (list 10 (string-ascii 50)),
    cognitive-enhancement-level: uint,
    memory-access-permissions: uint,
    social-interaction-rules: (string-ascii 500),
    privacy-settings: uint,
    backup-frequency: uint,
    custom-physics-rules: (string-ascii 1000)
  }
)

(define-map consciousness-instances
  { consciousness-id: uint }
  {
    owner: principal,
    pattern-id: uint,
    verification-id: uint,
    current-environment: uint,
    consciousness-state: (string-ascii 50),
    activity-level: uint,
    last-interaction: uint,
    total-interactions: uint,
    creation-timestamp: uint,
    last-migration: uint,
    resource-usage: uint,
    preferences: (string-ascii 1000),
    is-active: bool
  }
)

(define-map environment-inhabitants
  { environment-id: uint }
  { 
    consciousness-ids: (list 1000 uint),
    population-count: uint,
    interaction-matrix: (list 100 uint),
    social-dynamics: (string-ascii 500),
    collective-memory: (string-ascii 2000)
  }
)

(define-map interaction-logs
  { interaction-id: uint }
  {
    initiator: uint,
    target: uint,
    interaction-type: (string-ascii 100),
    environment-id: uint,
    interaction-data: (string-ascii 1000),
    timestamp: uint,
    duration: uint,
    success-score: uint
  }
)

(define-map consciousness-relationships
  { consciousness-a: uint, consciousness-b: uint }
  {
    relationship-type: (string-ascii 100),
    bond-strength: uint,
    interaction-count: uint,
    first-contact: uint,
    last-interaction: uint,
    shared-experiences: (list 50 uint)
  }
)

(define-map environment-access-control
  { environment-id: uint, consciousness-id: uint }
  { access-granted: bool, access-level: uint, granted-at: uint, expires-at: uint }
)

;; Public Functions

;; Create a new digital environment
(define-public (create-digital-environment
  (environment-name (string-ascii 200))
  (environment-type (string-ascii 100))
  (capacity uint)
  (physics-engine (string-ascii 100))
  (visual-fidelity uint)
  (interaction-complexity uint)
  (is-public bool)
  (access-fee uint)
)
  (let (
    (environment-id (+ (var-get total-environments) u1))
    (current-balance (stx-get-balance tx-sender))
    (resource-requirements (* capacity interaction-complexity visual-fidelity))
  )
    (asserts! (>= current-balance (var-get environment-creation-fee)) ERR_INSUFFICIENT_FUNDS)
    (asserts! (<= capacity MAX_ENVIRONMENT_CAPACITY) ERR_INVALID_ENVIRONMENT)
    (asserts! (> (len environment-name) u0) ERR_INVALID_ENVIRONMENT)
    (asserts! (<= visual-fidelity u100) ERR_INVALID_ENVIRONMENT)
    
    ;; Transfer creation fee
    (try! (stx-transfer? (var-get environment-creation-fee) tx-sender CONTRACT_OWNER))
    
    ;; Create environment record
    (map-set digital-environments
      { environment-id: environment-id }
      {
        creator: tx-sender,
        environment-name: environment-name,
        environment-type: environment-type,
        capacity: capacity,
        current-population: u0,
        physics-engine: physics-engine,
        visual-fidelity: visual-fidelity,
        interaction-complexity: interaction-complexity,
        resource-requirements: resource-requirements,
        created-at: stacks-block-height,
        last-updated: stacks-block-height,
        is-active: true,
        is-public: is-public,
        access-fee: access-fee
      }
    )
    
    ;; Initialize environment settings with defaults
    (map-set environment-settings
      { environment-id: environment-id }
      {
        gravity-simulation: true,
        time-dilation-factor: u100, ;; 1:1 time ratio
        sensory-input-channels: (list "visual" "auditory" "tactile" "olfactory" "gustatory"),
        cognitive-enhancement-level: u100,
        memory-access-permissions: u100,
        social-interaction-rules: "Standard social protocols enabled",
        privacy-settings: u50,
        backup-frequency: u144, ;; Daily backups (assuming 10min blocks)
        custom-physics-rules: "Standard physics simulation"
      }
    )
    
    ;; Initialize environment inhabitants
    (map-set environment-inhabitants
      { environment-id: environment-id }
      {
        consciousness-ids: (list),
        population-count: u0,
        interaction-matrix: (list),
        social-dynamics: "Unestablished",
        collective-memory: "Empty environment - awaiting first inhabitants"
      }
    )
    
    ;; Update contract state
    (var-set total-environments environment-id)
    (var-set contract-balance (+ (var-get contract-balance) (var-get environment-creation-fee)))
    
    (ok environment-id)
  )
)

;; Deploy consciousness to digital environment
(define-public (deploy-consciousness-to-environment
  (pattern-id uint)
  (verification-id uint)
  (environment-id uint)
  (initial-preferences (string-ascii 1000))
)
  (let (
    (consciousness-id (+ (var-get active-consciousnesses) u1))
    (environment-data (unwrap! (map-get? digital-environments { environment-id: environment-id }) ERR_ENVIRONMENT_NOT_FOUND))
    (inhabitants-data (unwrap! (map-get? environment-inhabitants { environment-id: environment-id }) ERR_ENVIRONMENT_NOT_FOUND))
    (current-balance (stx-get-balance tx-sender))
  )
    (asserts! (get is-active environment-data) ERR_ENVIRONMENT_NOT_FOUND)
    (asserts! (< (get current-population environment-data) (get capacity environment-data)) ERR_RESOURCE_LIMIT_EXCEEDED)
    (asserts! (>= current-balance (get access-fee environment-data)) ERR_INSUFFICIENT_FUNDS)
    
    ;; Transfer access fee if required
    (if (> (get access-fee environment-data) u0)
      (begin
        (try! (stx-transfer? (get access-fee environment-data) tx-sender (get creator environment-data)))
        true
      )
      true
    )
    
    ;; Create consciousness instance
    (map-set consciousness-instances
      { consciousness-id: consciousness-id }
      {
        owner: tx-sender,
        pattern-id: pattern-id,
        verification-id: verification-id,
        current-environment: environment-id,
        consciousness-state: "DEPLOYED",
        activity-level: u100,
        last-interaction: stacks-block-height,
        total-interactions: u0,
        creation-timestamp: stacks-block-height,
        last-migration: u0,
        resource-usage: u10,
        preferences: initial-preferences,
        is-active: true
      }
    )
    
    ;; Update environment population
    (map-set digital-environments
      { environment-id: environment-id }
      (merge environment-data {
        current-population: (+ (get current-population environment-data) u1),
        last-updated: stacks-block-height
      })
    )
    
    ;; Add to environment inhabitants
    (map-set environment-inhabitants
      { environment-id: environment-id }
      (merge inhabitants-data {
        consciousness-ids: (unwrap-panic (as-max-len? 
          (append (get consciousness-ids inhabitants-data) consciousness-id) u1000)),
        population-count: (+ (get population-count inhabitants-data) u1)
      })
    )
    
    ;; Update contract state
    (var-set active-consciousnesses consciousness-id)
    
    (ok consciousness-id)
  )
)

;; Migrate consciousness between environments
(define-public (migrate-consciousness
  (consciousness-id uint)
  (target-environment-id uint)
)
  (let (
    (consciousness-data (unwrap! (map-get? consciousness-instances { consciousness-id: consciousness-id }) ERR_CONSCIOUSNESS_NOT_FOUND))
    (source-env-data (unwrap! (map-get? digital-environments { environment-id: (get current-environment consciousness-data) }) ERR_ENVIRONMENT_NOT_FOUND))
    (target-env-data (unwrap! (map-get? digital-environments { environment-id: target-environment-id }) ERR_ENVIRONMENT_NOT_FOUND))
    (current-balance (stx-get-balance tx-sender))
  )
    (asserts! (is-eq tx-sender (get owner consciousness-data)) ERR_NOT_AUTHORIZED)
    (asserts! (get is-active consciousness-data) ERR_CONSCIOUSNESS_NOT_FOUND)
    (asserts! (get is-active target-env-data) ERR_ENVIRONMENT_NOT_FOUND)
    (asserts! (< (get current-population target-env-data) (get capacity target-env-data)) ERR_RESOURCE_LIMIT_EXCEEDED)
    (asserts! (>= current-balance (var-get migration-fee)) ERR_INSUFFICIENT_FUNDS)
    
    ;; Transfer migration fee
    (try! (stx-transfer? (var-get migration-fee) tx-sender CONTRACT_OWNER))
    
    ;; Update consciousness instance
    (map-set consciousness-instances
      { consciousness-id: consciousness-id }
      (merge consciousness-data {
        current-environment: target-environment-id,
        last-migration: stacks-block-height,
        consciousness-state: "MIGRATING"
      })
    )
    
    ;; Update source environment population
    (map-set digital-environments
      { environment-id: (get current-environment consciousness-data) }
      (merge source-env-data {
        current-population: (- (get current-population source-env-data) u1)
      })
    )
    
    ;; Update target environment population
    (map-set digital-environments
      { environment-id: target-environment-id }
      (merge target-env-data {
        current-population: (+ (get current-population target-env-data) u1)
      })
    )
    
    ;; Update contract balance
    (var-set contract-balance (+ (var-get contract-balance) (var-get migration-fee)))
    
    (ok true)
  )
)

;; Record consciousness interaction
(define-public (record-consciousness-interaction
  (initiator-id uint)
  (target-id uint)
  (interaction-type (string-ascii 100))
  (interaction-data (string-ascii 1000))
  (duration uint)
)
  (let (
    (interaction-id (+ (var-get total-interactions) u1))
    (initiator-data (unwrap! (map-get? consciousness-instances { consciousness-id: initiator-id }) ERR_CONSCIOUSNESS_NOT_FOUND))
    (target-data (unwrap! (map-get? consciousness-instances { consciousness-id: target-id }) ERR_CONSCIOUSNESS_NOT_FOUND))
    (environment-id (get current-environment initiator-data))
  )
    (asserts! (is-eq tx-sender (get owner initiator-data)) ERR_NOT_AUTHORIZED)
    (asserts! (is-eq environment-id (get current-environment target-data)) ERR_INVALID_ENVIRONMENT)
    (asserts! (get is-active initiator-data) ERR_CONSCIOUSNESS_NOT_FOUND)
    (asserts! (get is-active target-data) ERR_CONSCIOUSNESS_NOT_FOUND)
    
    ;; Record interaction
    (map-set interaction-logs
      { interaction-id: interaction-id }
      {
        initiator: initiator-id,
        target: target-id,
        interaction-type: interaction-type,
        environment-id: environment-id,
        interaction-data: interaction-data,
        timestamp: stacks-block-height,
        duration: duration,
        success-score: (+ u80 (mod stacks-block-height u21)) ;; Simulated success score
      }
    )
    
    ;; Update consciousness instances
    (map-set consciousness-instances
      { consciousness-id: initiator-id }
      (merge initiator-data {
        last-interaction: stacks-block-height,
        total-interactions: (+ (get total-interactions initiator-data) u1)
      })
    )
    
    (map-set consciousness-instances
      { consciousness-id: target-id }
      (merge target-data {
        last-interaction: stacks-block-height,
        total-interactions: (+ (get total-interactions target-data) u1)
      })
    )
    
    ;; Update relationship if exists, create if not
    (let ((relationship-key-1 { consciousness-a: initiator-id, consciousness-b: target-id })
          (relationship-key-2 { consciousness-a: target-id, consciousness-b: initiator-id }))
      (let ((existing-relationship (match (map-get? consciousness-relationships relationship-key-1)
        relationship-1 (some relationship-1)
        (map-get? consciousness-relationships relationship-key-2))))
        (match existing-relationship
          relationship-data (map-set consciousness-relationships
            relationship-key-1
            (merge relationship-data {
              interaction-count: (+ (get interaction-count relationship-data) u1),
              last-interaction: stacks-block-height,
              bond-strength: (if (>= (+ (get bond-strength relationship-data) u1) u100) u100 (+ (get bond-strength relationship-data) u1))
            })
          )
          ;; Create new relationship
          (map-set consciousness-relationships
            relationship-key-1
            {
              relationship-type: "acquaintance",
              bond-strength: u1,
              interaction-count: u1,
              first-contact: stacks-block-height,
              last-interaction: stacks-block-height,
              shared-experiences: (list interaction-id)
            }
          )
        )
      )
    )
    
    ;; Update contract state
    (var-set total-interactions interaction-id)
    
    (ok interaction-id)
  )
)

;; Update environment settings
(define-public (update-environment-settings
  (environment-id uint)
  (gravity-simulation bool)
  (time-dilation-factor uint)
  (cognitive-enhancement-level uint)
  (privacy-settings uint)
  (backup-frequency uint)
)
  (let ((environment-data (unwrap! (map-get? digital-environments { environment-id: environment-id }) ERR_ENVIRONMENT_NOT_FOUND)))
    (asserts! (is-eq tx-sender (get creator environment-data)) ERR_NOT_AUTHORIZED)
    (asserts! (<= time-dilation-factor u1000) ERR_INVALID_ENVIRONMENT) ;; Max 10x time dilation
    (asserts! (<= cognitive-enhancement-level u200) ERR_INVALID_ENVIRONMENT) ;; Max 2x enhancement
    (asserts! (<= privacy-settings u100) ERR_INVALID_ENVIRONMENT)
    
    (let ((current-settings (unwrap! (map-get? environment-settings { environment-id: environment-id }) ERR_ENVIRONMENT_NOT_FOUND)))
      (map-set environment-settings
        { environment-id: environment-id }
        (merge current-settings {
          gravity-simulation: gravity-simulation,
          time-dilation-factor: time-dilation-factor,
          cognitive-enhancement-level: cognitive-enhancement-level,
          privacy-settings: privacy-settings,
          backup-frequency: backup-frequency
        })
      )
    )
    
    (ok true)
  )
)

;; Read-Only Functions

;; Get environment data
(define-read-only (get-environment-data (environment-id uint))
  (map-get? digital-environments { environment-id: environment-id })
)

;; Get environment settings
(define-read-only (get-environment-settings (environment-id uint))
  (map-get? environment-settings { environment-id: environment-id })
)

;; Get consciousness instance data
(define-read-only (get-consciousness-data (consciousness-id uint))
  (map-get? consciousness-instances { consciousness-id: consciousness-id })
)

;; Get environment inhabitants
(define-read-only (get-environment-inhabitants (environment-id uint))
  (map-get? environment-inhabitants { environment-id: environment-id })
)

;; Get interaction log
(define-read-only (get-interaction-log (interaction-id uint))
  (map-get? interaction-logs { interaction-id: interaction-id })
)

;; Get relationship data
(define-read-only (get-consciousness-relationship (consciousness-a uint) (consciousness-b uint))
  (match (map-get? consciousness-relationships { consciousness-a: consciousness-a, consciousness-b: consciousness-b })
    relationship-1 (some relationship-1)
    (map-get? consciousness-relationships { consciousness-a: consciousness-b, consciousness-b: consciousness-a })
  )
)

;; Get total environments
(define-read-only (get-total-environments)
  (var-get total-environments)
)

;; Get active consciousnesses count
(define-read-only (get-active-consciousnesses)
  (var-get active-consciousnesses)
)

;; Get total interactions
(define-read-only (get-total-interactions)
  (var-get total-interactions)
)

;; Get environment creation fee
(define-read-only (get-environment-creation-fee)
  (var-get environment-creation-fee)
)

;; Get migration fee
(define-read-only (get-migration-fee)
  (var-get migration-fee)
)

;; Get system statistics
(define-read-only (get-system-statistics)
  {
    total-environments: (var-get total-environments),
    active-consciousnesses: (var-get active-consciousnesses),
    total-interactions: (var-get total-interactions),
    contract-balance: (var-get contract-balance)
  }
)
