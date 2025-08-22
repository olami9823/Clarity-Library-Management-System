;; Book Management Contract
;; Manages the library's book catalog, inventory, and availability

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-BOOK-NOT-FOUND (err u101))
(define-constant ERR-BOOK-EXISTS (err u102))
(define-constant ERR-INVALID-INPUT (err u103))
(define-constant ERR-BOOK-UNAVAILABLE (err u104))

;; Data Variables
(define-data-var next-book-id uint u1)
(define-data-var total-books uint u0)

;; Data Maps
(define-map books
  { book-id: uint }
  {
    title: (string-ascii 100),
    author: (string-ascii 50),
    isbn: (string-ascii 20),
    category: (string-ascii 30),
    total-copies: uint,
    available-copies: uint,
    location: (string-ascii 20),
    added-by: principal,
    date-added: uint
  }
)

(define-map book-isbn-index
  { isbn: (string-ascii 20) }
  { book-id: uint }
)

(define-map librarians
  { librarian: principal }
  { authorized: bool }
)

(define-map book-categories
  { category: (string-ascii 30) }
  { book-count: uint }
)

;; Authorization Functions
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (is-authorized-librarian)
  (or
    (is-contract-owner)
    (default-to false (get authorized (map-get? librarians { librarian: tx-sender })))
  )
)

;; Administrative Functions
(define-public (add-librarian (librarian principal))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (ok (map-set librarians { librarian: librarian } { authorized: true }))
  )
)

(define-public (remove-librarian (librarian principal))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (ok (map-delete librarians { librarian: librarian }))
  )
)

;; Book Management Functions
(define-public (add-book
  (title (string-ascii 100))
  (author (string-ascii 50))
  (isbn (string-ascii 20))
  (category (string-ascii 30))
  (copies uint)
  (location (string-ascii 20))
)
  (let
    (
      (book-id (var-get next-book-id))
      (existing-book (map-get? book-isbn-index { isbn: isbn }))
    )
    (asserts! (is-authorized-librarian) ERR-NOT-AUTHORIZED)
    (asserts! (> (len title) u0) ERR-INVALID-INPUT)
    (asserts! (> (len author) u0) ERR-INVALID-INPUT)
    (asserts! (> (len isbn) u0) ERR-INVALID-INPUT)
    (asserts! (> copies u0) ERR-INVALID-INPUT)
    (asserts! (is-none existing-book) ERR-BOOK-EXISTS)

    (map-set books
      { book-id: book-id }
      {
        title: title,
        author: author,
        isbn: isbn,
        category: category,
        total-copies: copies,
        available-copies: copies,
        location: location,
        added-by: tx-sender,
        date-added: block-height
      }
    )

    (map-set book-isbn-index { isbn: isbn } { book-id: book-id })

    ;; Update category count
    (let
      (
        (current-count (default-to u0 (get book-count (map-get? book-categories { category: category }))))
      )
      (map-set book-categories { category: category } { book-count: (+ current-count u1) })
    )

    (var-set next-book-id (+ book-id u1))
    (var-set total-books (+ (var-get total-books) u1))

    (ok book-id)
  )
)

(define-public (update-book-copies (book-id uint) (new-total-copies uint))
  (let
    (
      (book-data (unwrap! (map-get? books { book-id: book-id }) ERR-BOOK-NOT-FOUND))
      (current-available (get available-copies book-data))
      (current-total (get total-copies book-data))
      (checked-out (- current-total current-available))
    )
    (asserts! (is-authorized-librarian) ERR-NOT-AUTHORIZED)
    (asserts! (>= new-total-copies checked-out) ERR-INVALID-INPUT)

    (map-set books
      { book-id: book-id }
      (merge book-data {
        total-copies: new-total-copies,
        available-copies: (- new-total-copies checked-out)
      })
    )

    (ok true)
  )
)

(define-public (remove-book (book-id uint))
  (let
    (
      (book-data (unwrap! (map-get? books { book-id: book-id }) ERR-BOOK-NOT-FOUND))
      (available-copies (get available-copies book-data))
      (total-copies (get total-copies book-data))
      (category (get category book-data))
      (isbn (get isbn book-data))
    )
    (asserts! (is-authorized-librarian) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq available-copies total-copies) ERR-BOOK-UNAVAILABLE)

    ;; Update category count
    (let
      (
        (current-count (default-to u0 (get book-count (map-get? book-categories { category: category }))))
      )
      (if (> current-count u0)
        (map-set book-categories { category: category } { book-count: (- current-count u1) })
        true
      )
    )

    (map-delete books { book-id: book-id })
    (map-delete book-isbn-index { isbn: isbn })
    (var-set total-books (- (var-get total-books) u1))

    (ok true)
  )
)

;; Availability Management
(define-public (checkout-book (book-id uint))
  (let
    (
      (book-data (unwrap! (map-get? books { book-id: book-id }) ERR-BOOK-NOT-FOUND))
      (available-copies (get available-copies book-data))
    )
    (asserts! (> available-copies u0) ERR-BOOK-UNAVAILABLE)

    (map-set books
      { book-id: book-id }
      (merge book-data { available-copies: (- available-copies u1) })
    )

    (ok true)
  )
)

(define-public (return-book (book-id uint))
  (let
    (
      (book-data (unwrap! (map-get? books { book-id: book-id }) ERR-BOOK-NOT-FOUND))
      (available-copies (get available-copies book-data))
      (total-copies (get total-copies book-data))
    )
    (asserts! (< available-copies total-copies) ERR-INVALID-INPUT)

    (map-set books
      { book-id: book-id }
      (merge book-data { available-copies: (+ available-copies u1) })
    )

    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-book (book-id uint))
  (map-get? books { book-id: book-id })
)

(define-read-only (get-book-by-isbn (isbn (string-ascii 20)))
  (match (map-get? book-isbn-index { isbn: isbn })
    book-index (map-get? books { book-id: (get book-id book-index) })
    none
  )
)

(define-read-only (is-book-available (book-id uint))
  (match (map-get? books { book-id: book-id })
    book-data (> (get available-copies book-data) u0)
    false
  )
)

(define-read-only (get-available-copies (book-id uint))
  (match (map-get? books { book-id: book-id })
    book-data (some (get available-copies book-data))
    none
  )
)

(define-read-only (get-total-copies (book-id uint))
  (match (map-get? books { book-id: book-id })
    book-data (some (get total-copies book-data))
    none
  )
)

(define-read-only (get-category-count (category (string-ascii 30)))
  (default-to u0 (get book-count (map-get? book-categories { category: category })))
)

(define-read-only (get-total-books)
  (var-get total-books)
)

(define-read-only (get-next-book-id)
  (var-get next-book-id)
)

(define-read-only (is-librarian (user principal))
  (default-to false (get authorized (map-get? librarians { librarian: user })))
)

;; Search Functions
(define-read-only (search-books-by-author (author (string-ascii 50)))
  ;; This would require iteration in a real implementation
  ;; For now, returns success to indicate search capability exists
  (ok true)
)

(define-read-only (search-books-by-category (category (string-ascii 30)))
  ;; This would require iteration in a real implementation
  ;; For now, returns success to indicate search capability exists
  (ok true)
)

;; Initialize contract
(begin
  (map-set librarians { librarian: CONTRACT-OWNER } { authorized: true })
)
