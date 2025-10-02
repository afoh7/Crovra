;; Crovra - Creative Work Platform with Token Incentives
;; Showcase art, participate in exhibitions, earn rewards

(define-constant creator tx-sender)
(define-constant err-creator-only (err u400))
(define-constant err-unavailable (err u401))
(define-constant err-already-there (err u402))
(define-constant err-invalid-data (err u403))

(define-constant coin-name "Crovra Coin")
(define-constant coin-code "CVC")
(define-constant maximum-supply u60000000000)

(define-constant sketch-bonus u3500000)
(define-constant painting-bonus u6000000)
(define-constant sculpture-bonus u7500000)
(define-constant digital-bonus u5000000)

(define-data-var coin-circulation uint u0)
(define-data-var artwork-index uint u1)
(define-data-var gallery-index uint u1)

(define-map coin-balances principal uint)

(define-map artists
  principal
  {
    artist-alias: (string-ascii 30),
    pieces-created: uint,
    creativity-score: uint,
    artist-tier: uint,
    exhibition-count: uint,
    debut-block: uint
  }
)

(define-map artworks
  uint
  {
    artist: principal,
    art-form: (string-ascii 16),
    piece-title: (string-ascii 80),
    inspiration: (string-ascii 120),
    creativity-value: uint,
    minted-at: uint,
    authenticated: bool
  }
)

(define-map galleries
  uint
  {
    curator: principal,
    gallery-name: (string-ascii 60),
    theme: (string-ascii 100),
    required-score: uint,
    duration-blocks: uint,
    exhibitors: uint,
    prize-fund: uint,
    open: bool
  }
)

(define-map exhibitors
  { gallery-id: uint, artist: principal }
  {
    contributions: uint,
    featured: bool
  }
)

(define-read-only (coin-name-query)
  (ok coin-name)
)

(define-read-only (coin-code-query)
  (ok coin-code)
)

(define-read-only (get-coin-balance (account principal))
  (ok (default-to u0 (map-get? coin-balances account)))
)

(define-private (distribute-coins (recipient principal) (amount uint))
  (let (
    (current-bal (default-to u0 (map-get? coin-balances recipient)))
    (new-bal (+ current-bal amount))
    (new-circulation (+ (var-get coin-circulation) amount))
  )
    (asserts! (<= new-circulation maximum-supply) err-invalid-data)
    (map-set coin-balances recipient new-bal)
    (var-set coin-circulation new-circulation)
    (ok amount)
  )
)

(define-public (mint-artwork (form (string-ascii 16)) (title (string-ascii 80)) (inspiration (string-ascii 120)) (value uint))
  (let (
    (piece-id (var-get artwork-index))
    (artist-info (default-to 
      {artist-alias: "", pieces-created: u0, creativity-score: u0, artist-tier: u1, exhibition-count: u0, debut-block: block-height}
      (map-get? artists tx-sender)))
  )
    (asserts! (> value u0) err-invalid-data)
    (asserts! (> (len title) u0) err-invalid-data)
    
    (map-set artworks piece-id {
      artist: tx-sender,
      art-form: form,
      piece-title: title,
      inspiration: inspiration,
      creativity-value: value,
      minted-at: block-height,
      authenticated: false
    })
    
    (map-set artists tx-sender
      (merge artist-info {
        pieces-created: (+ (get pieces-created artist-info) u1),
        creativity-score: (+ (get creativity-score artist-info) value)
      })
    )
    
    (let (
      (reward (if (is-eq form "sketch") sketch-bonus
              (if (is-eq form "painting") painting-bonus
              (if (is-eq form "sculpture") sculpture-bonus
              digital-bonus))))
    )
      (try! (distribute-coins tx-sender reward))
    )
    
    (var-set artwork-index (+ piece-id u1))
    (ok piece-id)
  )
)

(define-public (open-gallery (name (string-ascii 60)) (theme (string-ascii 100)) (score-req uint) (duration uint))
  (let (
    (exhibit-id (var-get gallery-index))
  )
    (asserts! (> score-req u0) err-invalid-data)
    (asserts! (and (> duration u0) (<= duration u100)) err-invalid-data)
    
    (map-set galleries exhibit-id {
      curator: tx-sender,
      gallery-name: name,
      theme: theme,
      required-score: score-req,
      duration-blocks: duration,
      exhibitors: u0,
      prize-fund: u0,
      open: true
    })
    
    (var-set gallery-index (+ exhibit-id u1))
    (ok exhibit-id)
  )
)

(define-public (join-gallery (gallery-num uint))
  (let (
    (gallery-info (unwrap! (map-get? galleries gallery-num) err-unavailable))
    (artist-info (unwrap! (map-get? artists tx-sender) err-unavailable))
  )
    (asserts! (get open gallery-info) err-invalid-data)
    (asserts! (>= (get creativity-score artist-info) (get required-score gallery-info)) err-invalid-data)
    (asserts! (is-none (map-get? exhibitors {gallery-id: gallery-num, artist: tx-sender})) err-already-there)
    
    (map-set exhibitors {gallery-id: gallery-num, artist: tx-sender} {
      contributions: u0,
      featured: false
    })
    
    (map-set galleries gallery-num
      (merge gallery-info {exhibitors: (+ (get exhibitors gallery-info) u1)})
    )
    (ok true)
  )
)

(define-public (set-artist-alias (alias (string-ascii 30)))
  (let (
    (info (default-to 
      {artist-alias: "", pieces-created: u0, creativity-score: u0, artist-tier: u1, exhibition-count: u0, debut-block: block-height}
      (map-get? artists tx-sender)))
  )
    (asserts! (> (len alias) u0) err-invalid-data)
    (map-set artists tx-sender (merge info {artist-alias: alias}))
    (ok true)
  )
)

(define-read-only (get-artist-info (artist-addr principal))
  (map-get? artists artist-addr)
)

(define-read-only (get-artwork-details (piece-id uint))
  (map-get? artworks piece-id)
)

(define-read-only (get-gallery-details (gallery-num uint))
  (map-get? galleries gallery-num)
)

(define-read-only (check-exhibition (gallery-num uint) (artist-addr principal))
  (map-get? exhibitors {gallery-id: gallery-num, artist: artist-addr})
)

(define-public (authenticate-artwork (piece-id uint))
  (let (
    (artwork-data (unwrap! (map-get? artworks piece-id) err-unavailable))
  )
    (asserts! (is-eq tx-sender creator) err-creator-only)
    (map-set artworks piece-id (merge artwork-data {authenticated: true}))
    (ok true)
  )
)