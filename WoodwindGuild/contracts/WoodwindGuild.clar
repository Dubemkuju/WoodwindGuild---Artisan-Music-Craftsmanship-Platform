;; WoodwindGuild - Artisan Music Craftsmanship Platform
;; A blockchain-based platform for woodwind artisan training, craft mastery,
;; and guild member recognition system

;; Contract constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; Token constants
(define-constant token-name "WoodwindGuild Artisan Token")
(define-constant token-symbol "WAT")
(define-constant token-decimals u6)
(define-constant token-max-supply u52000000000) ;; 52k tokens with 6 decimals

;; Reward amounts (in micro-tokens)
(define-constant reward-craft u3100000) ;; 3.1 WAT
(define-constant reward-guild u8200000) ;; 8.2 WAT
(define-constant reward-mastery u18500000) ;; 18.5 WAT

;; Data variables
(define-data-var total-supply uint u0)
(define-data-var next-guild-id uint u1)
(define-data-var next-craft-id uint u1)

;; Token balances
(define-map token-balances principal uint)

;; Artisan profiles
(define-map artisan-profiles
  principal
  {
    guild-name: (string-ascii 18),
    craft-rank: (string-ascii 13), ;; "apprentice", "journeyman", "craftsman", "master", "grandmaster"
    crafts-completed: uint,
    guilds-founded: uint,
    total-craft-time: uint,
    artisan-skill: uint, ;; 1-5
    initiation-date: uint
  }
)

;; Guild workshops
(define-map guild-workshops
  uint
  {
    workshop-name: (string-ascii 13),
    craft-tradition: (string-ascii 10), ;; "traditional", "modern", "fusion", "innovative", "classical"
    mastery-level: (string-ascii 9), ;; "beginner", "skilled", "advanced", "master", "legend"
    duration: uint, ;; minutes
    skill-tempo: uint, ;; skill points per minute
    max-artisans: uint,
    guildmaster: principal,
    craft-count: uint,
    tradition-rating: uint ;; average tradition
  }
)

;; Craft sessions
(define-map craft-sessions
  uint
  {
    workshop-id: uint,
    artisan: principal,
    craft-technique: (string-ascii 10),
    session-time: uint, ;; minutes
    technique-precision: uint, ;; 1-5
    creative-expression: uint, ;; 1-5
    traditional-adherence: uint, ;; 1-5
    craft-notes: (string-ascii 15),
    session-date: uint,
    masterful: bool
  }
)

;; Workshop critiques
(define-map workshop-critiques
  { workshop-id: uint, critic: principal }
  {
    rating: uint, ;; 1-10
    critique-content: (string-ascii 15),
    teaching-mastery: (string-ascii 7), ;; "poor", "basic", "good", "strong", "expert", "master"
    critique-date: uint,
    acclaim-votes: uint
  }
)

;; Guild masteries
(define-map guild-masteries
  { artisan: principal, mastery: (string-ascii 15) }
  {
    mastery-date: uint,
    craft-total: uint
  }
)

;; Helper function to get or create profile
(define-private (get-or-create-profile (artisan principal))
  (match (map-get? artisan-profiles artisan)
    profile profile
    {
      guild-name: "",
      craft-rank: "apprentice",
      crafts-completed: u0,
      guilds-founded: u0,
      total-craft-time: u0,
      artisan-skill: u1,
      initiation-date: stacks-block-height
    }
  )
)

;; Token functions
(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-balance (user principal))
  (ok (default-to u0 (map-get? token-balances user)))
)

(define-private (mint-tokens (recipient principal) (amount uint))
  (let (
    (current-balance (default-to u0 (map-get? token-balances recipient)))
    (new-balance (+ current-balance amount))
    (new-total-supply (+ (var-get total-supply) amount))
  )
    (asserts! (<= new-total-supply token-max-supply) err-invalid-input)
    (map-set token-balances recipient new-balance)
    (var-set total-supply new-total-supply)
    (ok amount)
  )
)

;; Create guild workshop
(define-public (create-workshop (workshop-name (string-ascii 13)) (craft-tradition (string-ascii 10)) (mastery-level (string-ascii 9)) (duration uint) (skill-tempo uint) (max-artisans uint))
  (let (
    (workshop-id (var-get next-guild-id))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len workshop-name) u0) err-invalid-input)
    (asserts! (> duration u0) err-invalid-input)
    (asserts! (and (>= skill-tempo u1) (<= skill-tempo u10)) err-invalid-input)
    (asserts! (> max-artisans u0) err-invalid-input)
    
    (map-set guild-workshops workshop-id {
      workshop-name: workshop-name,
      craft-tradition: craft-tradition,
      mastery-level: mastery-level,
      duration: duration,
      skill-tempo: skill-tempo,
      max-artisans: max-artisans,
      guildmaster: tx-sender,
      craft-count: u0,
      tradition-rating: u0
    })
    
    ;; Update profile
    (map-set artisan-profiles tx-sender
      (merge profile {guilds-founded: (+ (get guilds-founded profile) u1)})
    )
    
    ;; Award guild creation tokens
    (try! (mint-tokens tx-sender reward-guild))
    
    (var-set next-guild-id (+ workshop-id u1))
    (print {action: "workshop-created", workshop-id: workshop-id, guildmaster: tx-sender})
    (ok workshop-id)
  )
)

;; Complete craft session
(define-public (complete-craft (workshop-id uint) (craft-technique (string-ascii 10)) (session-time uint) (technique-precision uint) (creative-expression uint) (traditional-adherence uint) (craft-notes (string-ascii 15)))
  (let (
    (craft-id (var-get next-craft-id))
    (workshop (unwrap! (map-get? guild-workshops workshop-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
    (average-skill (/ (+ technique-precision creative-expression traditional-adherence) u3))
    (masterful (>= average-skill u4))
  )
    (asserts! (> session-time u0) err-invalid-input)
    (asserts! (and (>= technique-precision u1) (<= technique-precision u5)) err-invalid-input)
    (asserts! (and (>= creative-expression u1) (<= creative-expression u5)) err-invalid-input)
    (asserts! (and (>= traditional-adherence u1) (<= traditional-adherence u5)) err-invalid-input)
    
    (map-set craft-sessions craft-id {
      workshop-id: workshop-id,
      artisan: tx-sender,
      craft-technique: craft-technique,
      session-time: session-time,
      technique-precision: technique-precision,
      creative-expression: creative-expression,
      traditional-adherence: traditional-adherence,
      craft-notes: craft-notes,
      session-date: stacks-block-height,
      masterful: masterful
    })
    
    ;; Update workshop stats if masterful
    (if masterful
      (let (
        (new-craft-count (+ (get craft-count workshop) u1))
        (current-tradition (* (get tradition-rating workshop) (get craft-count workshop)))
        (tradition-value average-skill)
        (new-tradition-rating (/ (+ current-tradition tradition-value) new-craft-count))
      )
        (map-set guild-workshops workshop-id
          (merge workshop {
            craft-count: new-craft-count,
            tradition-rating: new-tradition-rating
          })
        )
        true
      )
      true
    )
    
    ;; Update profile
    (if masterful
      (begin
        (map-set artisan-profiles tx-sender
          (merge profile {
            crafts-completed: (+ (get crafts-completed profile) u1),
            total-craft-time: (+ (get total-craft-time profile) (/ session-time u60)),
            artisan-skill: (+ (get artisan-skill profile) (/ technique-precision u35))
          })
        )
        (try! (mint-tokens tx-sender reward-craft))
        true
      )
      (begin
        (try! (mint-tokens tx-sender (/ reward-craft u11)))
        true
      )
    )
    
    (var-set next-craft-id (+ craft-id u1))
    (print {action: "craft-completed", craft-id: craft-id, workshop-id: workshop-id, masterful: masterful})
    (ok craft-id)
  )
)

;; Write workshop critique
(define-public (write-critique (workshop-id uint) (rating uint) (critique-content (string-ascii 15)) (teaching-mastery (string-ascii 7)))
  (let (
    (workshop (unwrap! (map-get? guild-workshops workshop-id) err-not-found))
  )
    (asserts! (and (>= rating u1) (<= rating u10)) err-invalid-input)
    (asserts! (> (len critique-content) u0) err-invalid-input)
    (asserts! (is-none (map-get? workshop-critiques {workshop-id: workshop-id, critic: tx-sender})) err-already-exists)
    
    (map-set workshop-critiques {workshop-id: workshop-id, critic: tx-sender} {
      rating: rating,
      critique-content: critique-content,
      teaching-mastery: teaching-mastery,
      critique-date: stacks-block-height,
      acclaim-votes: u0
    })
    
    (print {action: "critique-written", workshop-id: workshop-id, critic: tx-sender})
    (ok true)
  )
)

;; Vote acclaim for critique
(define-public (vote-acclaim (workshop-id uint) (critic principal))
  (let (
    (critique (unwrap! (map-get? workshop-critiques {workshop-id: workshop-id, critic: critic}) err-not-found))
  )
    (asserts! (not (is-eq tx-sender critic)) err-unauthorized)
    
    (map-set workshop-critiques {workshop-id: workshop-id, critic: critic}
      (merge critique {acclaim-votes: (+ (get acclaim-votes critique) u1)})
    )
    
    (print {action: "critique-acclaimed", workshop-id: workshop-id, critic: critic})
    (ok true)
  )
)

;; Update craft rank
(define-public (update-craft-rank (new-craft-rank (string-ascii 13)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-craft-rank) u0) err-invalid-input)
    
    (map-set artisan-profiles tx-sender (merge profile {craft-rank: new-craft-rank}))
    
    (print {action: "craft-rank-updated", artisan: tx-sender, rank: new-craft-rank})
    (ok true)
  )
)

;; Claim guild mastery
(define-public (claim-mastery (mastery (string-ascii 15)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (is-none (map-get? guild-masteries {artisan: tx-sender, mastery: mastery})) err-already-exists)
    
    ;; Check mastery requirements
    (let (
      (mastery-achieved
        (if (is-eq mastery "craft-virtuoso") (>= (get crafts-completed profile) u45)
        (if (is-eq mastery "guild-founder") (>= (get guilds-founded profile) u7)
        false)))
    )
      (asserts! mastery-achieved err-unauthorized)
      
      ;; Record mastery
      (map-set guild-masteries {artisan: tx-sender, mastery: mastery} {
        mastery-date: stacks-block-height,
        craft-total: (get crafts-completed profile)
      })
      
      ;; Award mastery tokens
      (try! (mint-tokens tx-sender reward-mastery))
      
      (print {action: "mastery-claimed", artisan: tx-sender, mastery: mastery})
      (ok true)
    )
  )
)

;; Update guild name
(define-public (update-guild-name (new-guild-name (string-ascii 18)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-guild-name) u0) err-invalid-input)
    (map-set artisan-profiles tx-sender (merge profile {guild-name: new-guild-name}))
    (print {action: "guild-name-updated", artisan: tx-sender})
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-artisan-profile (artisan principal))
  (map-get? artisan-profiles artisan)
)

(define-read-only (get-guild-workshop (workshop-id uint))
  (map-get? guild-workshops workshop-id)
)

(define-read-only (get-craft-session (craft-id uint))
  (map-get? craft-sessions craft-id)
)

(define-read-only (get-workshop-critique (workshop-id uint) (critic principal))
  (map-get? workshop-critiques {workshop-id: workshop-id, critic: critic})
)

(define-read-only (get-mastery (artisan principal) (mastery (string-ascii 15)))
  (map-get? guild-masteries {artisan: artisan, mastery: mastery})
)