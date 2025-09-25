;; Immortality Research Rewards Contract
;; Distributes research incentive tokens and tracks research contributions
;; Implements milestone-based rewards and manages community governance
;; Incentivizes breakthrough discoveries in consciousness transfer technology

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u400))
(define-constant ERR_RESEARCH_NOT_FOUND (err u401))
(define-constant ERR_INVALID_RESEARCH (err u402))
(define-constant ERR_INSUFFICIENT_TOKENS (err u403))
(define-constant ERR_ALREADY_REWARDED (err u404))
(define-constant ERR_MILESTONE_NOT_MET (err u405))
(define-constant ERR_INVALID_PROPOSAL (err u406))
(define-constant TOKEN_NAME "Immortality Research Token")
(define-constant TOKEN_SYMBOL "IRT")
(define-constant TOKEN_DECIMALS u6)
(define-constant TOTAL_SUPPLY u1000000000000) ;; 1 million tokens with 6 decimals
(define-constant RESEARCH_SUBMISSION_REWARD u10000) ;; 0.01 IRT
(define-constant BREAKTHROUGH_BONUS u1000000) ;; 1 IRT
(define-constant PEER_REVIEW_REWARD u5000) ;; 0.005 IRT
(define-constant MILESTONE_BASE_REWARD u100000) ;; 0.1 IRT

;; Data Variables
(define-data-var total-research-submissions uint u0)
(define-data-var total-rewards-distributed uint u0)
(define-data-var breakthrough-count uint u0)
(define-data-var token-supply uint TOTAL_SUPPLY)
(define-data-var governance-threshold uint u100000) ;; Minimum tokens to propose
(define-data-var active-proposals uint u0)

;; SIP-010 Token Implementation
(define-fungible-token immortality-research-token TOTAL_SUPPLY)

;; Data Maps
(define-map research-submissions
  { research-id: uint }
  {
    researcher: principal,
    research-title: (string-ascii 500),
    research-category: (string-ascii 100),
    research-summary: (string-ascii 2000),
    methodology: (string-ascii 1500),
    expected-impact: uint,
    submission-timestamp: uint,
    peer-review-count: uint,
    average-rating: uint,
    is-breakthrough: bool,
    rewards-claimed: bool,
    total-rewards: uint,
    verification-status: (string-ascii 50)
  }
)

(define-map researcher-profiles
  { researcher: principal }
  {
    total-submissions: uint,
    breakthrough-discoveries: uint,
    peer-reviews-given: uint,
    total-rewards-earned: uint,
    reputation-score: uint,
    specialization: (string-ascii 200),
    institution: (string-ascii 300),
    registration-date: uint,
    is-verified: bool
  }
)

(define-map peer-reviews
  { research-id: uint, reviewer: principal }
  {
    rating: uint,
    review-comments: (string-ascii 1000),
    technical-accuracy: uint,
    innovation-score: uint,
    practical-application: uint,
    review-timestamp: uint,
    reviewer-qualification: uint,
    is-anonymous: bool
  }
)

(define-map research-milestones
  { milestone-id: uint }
  {
    milestone-name: (string-ascii 200),
    description: (string-ascii 1000),
    target-metrics: (list 10 uint),
    reward-amount: uint,
    deadline: uint,
    is-achieved: bool,
    achieved-by: (optional principal),
    achievement-date: (optional uint),
    verification-required: bool
  }
)

(define-map governance-proposals
  { proposal-id: uint }
  {
    proposer: principal,
    proposal-type: (string-ascii 100),
    title: (string-ascii 300),
    description: (string-ascii 2000),
    proposed-changes: (string-ascii 1500),
    voting-deadline: uint,
    votes-for: uint,
    votes-against: uint,
    total-votes: uint,
    is-executed: bool,
    execution-timestamp: (optional uint)
  }
)

(define-map governance-votes
  { proposal-id: uint, voter: principal }
  { vote: bool, voting-power: uint, timestamp: uint }
)

(define-map collaboration-networks
  { collaboration-id: uint }
  {
    lead-researcher: principal,
    collaborators: (list 20 principal),
    research-focus: (string-ascii 300),
    shared-resources: uint,
    collective-rewards: uint,
    formation-date: uint,
    is-active: bool
  }
)

(define-map token-balances
  { holder: principal }
  { balance: uint }
)

;; SIP-010 Token Functions

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (is-eq tx-sender sender) ERR_NOT_AUTHORIZED)
    (ft-transfer? immortality-research-token amount sender recipient)
  )
)

(define-read-only (get-name)
  (ok TOKEN_NAME)
)

(define-read-only (get-symbol)
  (ok TOKEN_SYMBOL)
)

(define-read-only (get-decimals)
  (ok TOKEN_DECIMALS)
)

(define-read-only (get-balance (who principal))
  (ok (ft-get-balance immortality-research-token who))
)

(define-read-only (get-total-supply)
  (ok (ft-get-supply immortality-research-token))
)

(define-read-only (get-token-uri)
  (ok none)
)

;; Public Functions

;; Register as researcher
(define-public (register-researcher
  (specialization (string-ascii 200))
  (institution (string-ascii 300))
)
  (let ((current-profile (map-get? researcher-profiles { researcher: tx-sender })))
    (asserts! (is-none current-profile) ERR_INVALID_RESEARCH) ;; Prevent double registration
    
    (map-set researcher-profiles
      { researcher: tx-sender }
      {
        total-submissions: u0,
        breakthrough-discoveries: u0,
        peer-reviews-given: u0,
        total-rewards-earned: u0,
        reputation-score: u100, ;; Starting reputation
        specialization: specialization,
        institution: institution,
        registration-date: stacks-block-height,
        is-verified: false
      }
    )
    
    ;; Award registration bonus
    (try! (ft-mint? immortality-research-token u50000 tx-sender)) ;; 0.05 IRT registration bonus
    
    (ok true)
  )
)

;; Submit research for review and rewards
(define-public (submit-research
  (research-title (string-ascii 500))
  (research-category (string-ascii 100))
  (research-summary (string-ascii 2000))
  (methodology (string-ascii 1500))
  (expected-impact uint)
)
  (let (
    (research-id (+ (var-get total-research-submissions) u1))
    (researcher-profile (unwrap! (map-get? researcher-profiles { researcher: tx-sender }) ERR_RESEARCH_NOT_FOUND))
  )
    (asserts! (<= expected-impact u100) ERR_INVALID_RESEARCH)
    (asserts! (> (len research-title) u0) ERR_INVALID_RESEARCH)
    
    ;; Create research submission
    (map-set research-submissions
      { research-id: research-id }
      {
        researcher: tx-sender,
        research-title: research-title,
        research-category: research-category,
        research-summary: research-summary,
        methodology: methodology,
        expected-impact: expected-impact,
        submission-timestamp: stacks-block-height,
        peer-review-count: u0,
        average-rating: u0,
        is-breakthrough: false,
        rewards-claimed: false,
        total-rewards: u0,
        verification-status: "PENDING"
      }
    )
    
    ;; Update researcher profile
    (map-set researcher-profiles
      { researcher: tx-sender }
      (merge researcher-profile {
        total-submissions: (+ (get total-submissions researcher-profile) u1)
      })
    )
    
    ;; Award submission reward
    (try! (ft-mint? immortality-research-token RESEARCH_SUBMISSION_REWARD tx-sender))
    
    ;; Update contract state
    (var-set total-research-submissions research-id)
    (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) RESEARCH_SUBMISSION_REWARD))
    
    (ok research-id)
  )
)

;; Submit peer review
(define-public (submit-peer-review
  (research-id uint)
  (rating uint)
  (review-comments (string-ascii 1000))
  (technical-accuracy uint)
  (innovation-score uint)
  (practical-application uint)
  (is-anonymous bool)
)
  (let (
    (research-data (unwrap! (map-get? research-submissions { research-id: research-id }) ERR_RESEARCH_NOT_FOUND))
    (reviewer-profile (unwrap! (map-get? researcher-profiles { researcher: tx-sender }) ERR_RESEARCH_NOT_FOUND))
    (existing-review (map-get? peer-reviews { research-id: research-id, reviewer: tx-sender }))
  )
    (asserts! (is-none existing-review) ERR_ALREADY_REWARDED) ;; Prevent duplicate reviews
    (asserts! (not (is-eq tx-sender (get researcher research-data))) ERR_INVALID_RESEARCH) ;; Can't review own work
    (asserts! (<= rating u100) ERR_INVALID_RESEARCH)
    (asserts! (<= technical-accuracy u100) ERR_INVALID_RESEARCH)
    (asserts! (<= innovation-score u100) ERR_INVALID_RESEARCH)
    
    ;; Create peer review
    (map-set peer-reviews
      { research-id: research-id, reviewer: tx-sender }
      {
        rating: rating,
        review-comments: review-comments,
        technical-accuracy: technical-accuracy,
        innovation-score: innovation-score,
        practical-application: practical-application,
        review-timestamp: stacks-block-height,
        reviewer-qualification: (get reputation-score reviewer-profile),
        is-anonymous: is-anonymous
      }
    )
    
    ;; Update research submission with new review
    (let (
      (new-review-count (+ (get peer-review-count research-data) u1))
      (new-average-rating (/ (+ (* (get average-rating research-data) (get peer-review-count research-data)) rating) new-review-count))
    )
      (map-set research-submissions
        { research-id: research-id }
        (merge research-data {
          peer-review-count: new-review-count,
          average-rating: new-average-rating,
          verification-status: (if (>= new-review-count u3) "VERIFIED" "PENDING")
        })
      )
    )
    
    ;; Update reviewer profile
    (map-set researcher-profiles
      { researcher: tx-sender }
      (merge reviewer-profile {
        peer-reviews-given: (+ (get peer-reviews-given reviewer-profile) u1),
        reputation-score: (if (>= (+ (get reputation-score reviewer-profile) u1) u200) u200 (+ (get reputation-score reviewer-profile) u1))
      })
    )
    
    ;; Award peer review reward
    (try! (ft-mint? immortality-research-token PEER_REVIEW_REWARD tx-sender))
    (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) PEER_REVIEW_REWARD))
    
    (ok true)
  )
)

;; Mark research as breakthrough (owner only)
(define-public (mark-breakthrough (research-id uint))
  (let ((research-data (unwrap! (map-get? research-submissions { research-id: research-id }) ERR_RESEARCH_NOT_FOUND)))
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (is-eq (get verification-status research-data) "VERIFIED") ERR_MILESTONE_NOT_MET)
    (asserts! (not (get is-breakthrough research-data)) ERR_ALREADY_REWARDED)
    
    ;; Mark as breakthrough
    (map-set research-submissions
      { research-id: research-id }
      (merge research-data { is-breakthrough: true })
    )
    
    ;; Award breakthrough bonus
    (try! (ft-mint? immortality-research-token BREAKTHROUGH_BONUS (get researcher research-data)))
    
    ;; Update researcher profile
    (let ((researcher-profile (unwrap-panic (map-get? researcher-profiles { researcher: (get researcher research-data) }))))
      (map-set researcher-profiles
        { researcher: (get researcher research-data) }
        (merge researcher-profile {
          breakthrough-discoveries: (+ (get breakthrough-discoveries researcher-profile) u1),
          reputation-score: (if (>= (+ (get reputation-score researcher-profile) u50) u300) u300 (+ (get reputation-score researcher-profile) u50))
        })
      )
    )
    
    ;; Update contract state
    (var-set breakthrough-count (+ (var-get breakthrough-count) u1))
    (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) BREAKTHROUGH_BONUS))
    
    (ok true)
  )
)

;; Create research milestone
(define-public (create-research-milestone
  (milestone-name (string-ascii 200))
  (description (string-ascii 1000))
  (target-metrics (list 10 uint))
  (reward-amount uint)
  (deadline uint)
)
  (let ((milestone-id (+ u1 (fold + (list u0 u0 u0 u0 u0) u0)))) ;; Simple counter
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (> deadline stacks-block-height) ERR_INVALID_PROPOSAL)
    (asserts! (> reward-amount u0) ERR_INVALID_PROPOSAL)
    
    (map-set research-milestones
      { milestone-id: milestone-id }
      {
        milestone-name: milestone-name,
        description: description,
        target-metrics: target-metrics,
        reward-amount: reward-amount,
        deadline: deadline,
        is-achieved: false,
        achieved-by: none,
        achievement-date: none,
        verification-required: true
      }
    )
    
    (ok milestone-id)
  )
)

;; Create governance proposal
(define-public (create-governance-proposal
  (proposal-type (string-ascii 100))
  (title (string-ascii 300))
  (description (string-ascii 2000))
  (proposed-changes (string-ascii 1500))
  (voting-duration uint)
)
  (let (
    (proposal-id (+ (var-get active-proposals) u1))
    (proposer-balance (ft-get-balance immortality-research-token tx-sender))
  )
    (asserts! (>= proposer-balance (var-get governance-threshold)) ERR_NOT_AUTHORIZED)
    (asserts! (> voting-duration u0) ERR_INVALID_PROPOSAL)
    (asserts! (> (len title) u0) ERR_INVALID_PROPOSAL)
    
    (map-set governance-proposals
      { proposal-id: proposal-id }
      {
        proposer: tx-sender,
        proposal-type: proposal-type,
        title: title,
        description: description,
        proposed-changes: proposed-changes,
        voting-deadline: (+ stacks-block-height voting-duration),
        votes-for: u0,
        votes-against: u0,
        total-votes: u0,
        is-executed: false,
        execution-timestamp: none
      }
    )
    
    (var-set active-proposals proposal-id)
    (ok proposal-id)
  )
)

;; Vote on governance proposal
(define-public (vote-on-proposal (proposal-id uint) (vote bool))
  (let (
    (proposal-data (unwrap! (map-get? governance-proposals { proposal-id: proposal-id }) ERR_INVALID_PROPOSAL))
    (voter-balance (ft-get-balance immortality-research-token tx-sender))
    (existing-vote (map-get? governance-votes { proposal-id: proposal-id, voter: tx-sender }))
  )
    (asserts! (is-none existing-vote) ERR_ALREADY_REWARDED)
    (asserts! (< stacks-block-height (get voting-deadline proposal-data)) ERR_INVALID_PROPOSAL)
    (asserts! (> voter-balance u0) ERR_INSUFFICIENT_TOKENS)
    
    ;; Record vote
    (map-set governance-votes
      { proposal-id: proposal-id, voter: tx-sender }
      { vote: vote, voting-power: voter-balance, timestamp: stacks-block-height }
    )
    
    ;; Update proposal vote counts
    (map-set governance-proposals
      { proposal-id: proposal-id }
      (merge proposal-data {
        votes-for: (if vote (+ (get votes-for proposal-data) voter-balance) (get votes-for proposal-data)),
        votes-against: (if vote (get votes-against proposal-data) (+ (get votes-against proposal-data) voter-balance)),
        total-votes: (+ (get total-votes proposal-data) voter-balance)
      })
    )
    
    (ok true)
  )
)

;; Read-Only Functions

;; Get research submission
(define-read-only (get-research-submission (research-id uint))
  (map-get? research-submissions { research-id: research-id })
)

;; Get researcher profile
(define-read-only (get-researcher-profile (researcher principal))
  (map-get? researcher-profiles { researcher: researcher })
)

;; Get peer review
(define-read-only (get-peer-review (research-id uint) (reviewer principal))
  (map-get? peer-reviews { research-id: research-id, reviewer: reviewer })
)

;; Get research milestone
(define-read-only (get-research-milestone (milestone-id uint))
  (map-get? research-milestones { milestone-id: milestone-id })
)

;; Get governance proposal
(define-read-only (get-governance-proposal (proposal-id uint))
  (map-get? governance-proposals { proposal-id: proposal-id })
)

;; Get total research submissions
(define-read-only (get-total-research-submissions)
  (var-get total-research-submissions)
)

;; Get total rewards distributed
(define-read-only (get-total-rewards-distributed)
  (var-get total-rewards-distributed)
)

;; Get breakthrough count
(define-read-only (get-breakthrough-count)
  (var-get breakthrough-count)
)

;; Get system statistics
(define-read-only (get-system-statistics)
  {
    total-research-submissions: (var-get total-research-submissions),
    total-rewards-distributed: (var-get total-rewards-distributed),
    breakthrough-count: (var-get breakthrough-count),
    active-proposals: (var-get active-proposals),
    token-supply: (var-get token-supply)
  }
)

;; Get governance threshold
(define-read-only (get-governance-threshold)
  (var-get governance-threshold)
)
