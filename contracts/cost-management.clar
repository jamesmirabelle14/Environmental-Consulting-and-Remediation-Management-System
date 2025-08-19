;; Cost Management Contract
;; Manages project budgets, expense tracking, and financial reporting

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u400))
(define-constant ERR-BUDGET-NOT-FOUND (err u401))
(define-constant ERR-BUDGET-ALREADY-EXISTS (err u402))
(define-constant ERR-INVALID-INPUT (err u403))
(define-constant ERR-EXPENSE-NOT-FOUND (err u404))
(define-constant ERR-INVALID-STATUS (err u405))
(define-constant ERR-INSUFFICIENT-BUDGET (err u406))
(define-constant ERR-PAYMENT-NOT-FOUND (err u407))
(define-constant ERR-ALREADY-APPROVED (err u408))
(define-constant ERR-INVALID-AMOUNT (err u409))

;; Data Variables
(define-data-var budget-counter uint u0)
(define-data-var expense-counter uint u0)
(define-data-var payment-counter uint u0)

;; Budget Status Types
(define-constant BUDGET-STATUS-DRAFT u1)
(define-constant BUDGET-STATUS-ACTIVE u2)
(define-constant BUDGET-STATUS-FROZEN u3)
(define-constant BUDGET-STATUS-CLOSED u4)
(define-constant BUDGET-STATUS-EXCEEDED u5)

;; Expense Status Types
(define-constant EXPENSE-STATUS-PENDING u1)
(define-constant EXPENSE-STATUS-APPROVED u2)
(define-constant EXPENSE-STATUS-REJECTED u3)
(define-constant EXPENSE-STATUS-PAID u4)
(define-constant EXPENSE-STATUS-CANCELLED u5)

;; Payment Status Types
(define-constant PAYMENT-STATUS-SCHEDULED u1)
(define-constant PAYMENT-STATUS-PROCESSING u2)
(define-constant PAYMENT-STATUS-COMPLETED u3)
(define-constant PAYMENT-STATUS-FAILED u4)
(define-constant PAYMENT-STATUS-CANCELLED u5)

;; Data Maps
(define-map project-budgets
  { budget-id: uint }
  {
    project-id: (string-ascii 50),
    site-id: (string-ascii 50),
    budget-name: (string-ascii 200),
    total-budget: uint,
    allocated-budget: uint,
    spent-budget: uint,
    remaining-budget: uint,
    status: uint,
    fiscal-year: uint,
    start-date: uint,
    end-date: uint,
    created-by: principal,
    approved-by: (optional principal),
    created-at: uint,
    last-updated: uint
  }
)

(define-map budget-categories
  { budget-id: uint, category: (string-ascii 100) }
  {
    allocated-amount: uint,
    spent-amount: uint,
    remaining-amount: uint,
    percentage-of-total: uint,
    description: (string-ascii 500),
    is-active: bool
  }
)

(define-map project-expenses
  { expense-id: uint }
  {
    budget-id: uint,
    category: (string-ascii 100),
    description: (string-ascii 500),
    amount: uint,
    expense-date: uint,
    vendor: (string-ascii 200),
    invoice-number: (string-ascii 100),
    receipt-hash: (string-ascii 64),
    status: uint,
    submitted-by: principal,
    approved-by: (optional principal),
    approval-date: (optional uint),
    rejection-reason: (string-ascii 500),
    milestone-id: (optional uint),
    payment-due-date: uint
  }
)

(define-map expense-payments
  { payment-id: uint }
  {
    expense-id: uint,
    amount: uint,
    payment-date: uint,
    payment-method: (string-ascii 100),
    transaction-hash: (string-ascii 64),
    status: uint,
    processed-by: principal,
    confirmation-number: (string-ascii 100),
    notes: (string-ascii 500)
  }
)

(define-map cost-analysis
  { project-id: (string-ascii 50), analysis-date: uint }
  {
    total-planned-cost: uint,
    total-actual-cost: uint,
    cost-variance: int,
    cost-variance-percentage: int,
    budget-utilization: uint,
    cost-per-milestone: uint,
    efficiency-rating: uint,
    projected-final-cost: uint,
    analysis-notes: (string-ascii 1000)
  }
)

(define-map financial-permissions
  { project-id: (string-ascii 50), user: principal }
  { can-view: bool, can-submit: bool, can-approve: bool, can-manage: bool }
)

(define-map audit-log
  { project-id: (string-ascii 50), timestamp: uint }
  {
    action: (string-ascii 100),
    performed-by: principal,
    amount: uint,
    details: (string-ascii 500),
    affected-budget: (optional uint),
    affected-expense: (optional uint),
    affected-payment: (optional uint)
  }
)

;; Authorization Functions
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (can-view-finances (project-id (string-ascii 50)))
  (or
    (is-contract-owner)
    (default-to false (get can-view (map-get? financial-permissions { project-id: project-id, user: tx-sender })))
  )
)

(define-private (can-submit-expenses (project-id (string-ascii 50)))
  (or
    (is-contract-owner)
    (default-to false (get can-submit (map-get? financial-permissions { project-id: project-id, user: tx-sender })))
  )
)

(define-private (can-approve-expenses (project-id (string-ascii 50)))
  (or
    (is-contract-owner)
    (default-to false (get can-approve (map-get? financial-permissions { project-id: project-id, user: tx-sender })))
  )
)

(define-private (can-manage-budget (project-id (string-ascii 50)))
  (or
    (is-contract-owner)
    (default-to false (get can-manage (map-get? financial-permissions { project-id: project-id, user: tx-sender })))
  )
)

;; Validation Functions
(define-private (is-valid-budget-status (status uint))
  (and (>= status u1) (<= status u5))
)

(define-private (is-valid-expense-status (status uint))
  (and (>= status u1) (<= status u5))
)

(define-private (is-valid-payment-status (status uint))
  (and (>= status u1) (<= status u5))
)

(define-private (is-valid-amount (amount uint))
  (> amount u0)
)

;; Public Functions

;; Create project budget
(define-public (create-project-budget
  (project-id (string-ascii 50))
  (site-id (string-ascii 50))
  (budget-name (string-ascii 200))
  (total-budget uint)
  (fiscal-year uint)
  (start-date uint)
  (end-date uint)
)
  (let ((budget-id (+ (var-get budget-counter) u1)))
    (asserts! (> (len project-id) u0) ERR-INVALID-INPUT)
    (asserts! (> (len budget-name) u0) ERR-INVALID-INPUT)
    (asserts! (is-valid-amount total-budget) ERR-INVALID-AMOUNT)
    (asserts! (< start-date end-date) ERR-INVALID-INPUT)
    (asserts! (can-manage-budget project-id) ERR-NOT-AUTHORIZED)

    (map-set project-budgets
      { budget-id: budget-id }
      {
        project-id: project-id,
        site-id: site-id,
        budget-name: budget-name,
        total-budget: total-budget,
        allocated-budget: u0,
        spent-budget: u0,
        remaining-budget: total-budget,
        status: BUDGET-STATUS-DRAFT,
        fiscal-year: fiscal-year,
        start-date: start-date,
        end-date: end-date,
        created-by: tx-sender,
        approved-by: none,
        created-at: block-height,
        last-updated: block-height
      }
    )

    (var-set budget-counter budget-id)

    ;; Log audit trail
    (log-financial-action project-id "BUDGET-CREATED" total-budget "Project budget created" (some budget-id) none none)
    (ok budget-id)
  )
)

;; Allocate budget to category
(define-public (allocate-budget-to-category
  (budget-id uint)
  (category (string-ascii 100))
  (allocated-amount uint)
  (description (string-ascii 500))
)
  (let ((budget-data (map-get? project-budgets { budget-id: budget-id })))
    (asserts! (is-some budget-data) ERR-BUDGET-NOT-FOUND)
    (asserts! (can-manage-budget (get project-id (unwrap-panic budget-data))) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-amount allocated-amount) ERR-INVALID-AMOUNT)
    (asserts! (> (len category) u0) ERR-INVALID-INPUT)

    (let ((current-allocated (get allocated-budget (unwrap-panic budget-data))))
      (asserts! (<= (+ current-allocated allocated-amount) (get total-budget (unwrap-panic budget-data))) ERR-INSUFFICIENT-BUDGET)

      ;; Update budget category
      (map-set budget-categories
        { budget-id: budget-id, category: category }
        {
          allocated-amount: allocated-amount,
          spent-amount: u0,
          remaining-amount: allocated-amount,
          percentage-of-total: (/ (* allocated-amount u100) (get total-budget (unwrap-panic budget-data))),
          description: description,
          is-active: true
        }
      )

      ;; Update total allocated budget
      (map-set project-budgets
        { budget-id: budget-id }
        (merge (unwrap-panic budget-data) {
          allocated-budget: (+ current-allocated allocated-amount),
          remaining-budget: (- (get total-budget (unwrap-panic budget-data)) (+ current-allocated allocated-amount)),
          last-updated: block-height
        })
      )

      ;; Log audit trail
      (log-financial-action
        (get project-id (unwrap-panic budget-data))
        "BUDGET-ALLOCATED"
        allocated-amount
        "Budget allocated to category"
        (some budget-id)
        none
        none
      )
      (ok true)
    )
  )
)

;; Submit expense
(define-public (submit-expense
  (budget-id uint)
  (category (string-ascii 100))
  (description (string-ascii 500))
  (amount uint)
  (vendor (string-ascii 200))
  (invoice-number (string-ascii 100))
  (receipt-hash (string-ascii 64))
  (milestone-id (optional uint))
  (payment-due-date uint)
)
  (let (
    (expense-id (+ (var-get expense-counter) u1))
    (budget-data (map-get? project-budgets { budget-id: budget-id }))
  )
    (asserts! (is-some budget-data) ERR-BUDGET-NOT-FOUND)
    (asserts! (can-submit-expenses (get project-id (unwrap-panic budget-data))) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-amount amount) ERR-INVALID-AMOUNT)
    (asserts! (> (len description) u0) ERR-INVALID-INPUT)
    (asserts! (> (len vendor) u0) ERR-INVALID-INPUT)
    (asserts! (> payment-due-date block-height) ERR-INVALID-INPUT)

    ;; Check if category has sufficient budget
    (let ((category-data (map-get? budget-categories { budget-id: budget-id, category: category })))
      (asserts! (is-some category-data) ERR-BUDGET-NOT-FOUND)
      (asserts! (<= amount (get remaining-amount (unwrap-panic category-data))) ERR-INSUFFICIENT-BUDGET)

      (map-set project-expenses
        { expense-id: expense-id }
        {
          budget-id: budget-id,
          category: category,
          description: description,
          amount: amount,
          expense-date: block-height,
          vendor: vendor,
          invoice-number: invoice-number,
          receipt-hash: receipt-hash,
          status: EXPENSE-STATUS-PENDING,
          submitted-by: tx-sender,
          approved-by: none,
          approval-date: none,
          rejection-reason: "",
          milestone-id: milestone-id,
          payment-due-date: payment-due-date
        }
      )

      (var-set expense-counter expense-id)

      ;; Log audit trail
      (log-financial-action
        (get project-id (unwrap-panic budget-data))
        "EXPENSE-SUBMITTED"
        amount
        "Expense submitted for approval"
        (some budget-id)
        (some expense-id)
        none
      )
      (ok expense-id)
    )
  )
)

;; Approve expense
(define-public (approve-expense
  (expense-id uint)
  (approved bool)
  (rejection-reason (string-ascii 500))
)
  (let ((expense-data (map-get? project-expenses { expense-id: expense-id })))
    (asserts! (is-some expense-data) ERR-EXPENSE-NOT-FOUND)

    (let ((budget-data (map-get? project-budgets { budget-id: (get budget-id (unwrap-panic expense-data)) })))
      (asserts! (is-some budget-data) ERR-BUDGET-NOT-FOUND)
      (asserts! (can-approve-expenses (get project-id (unwrap-panic budget-data))) ERR-NOT-AUTHORIZED)
      (asserts! (is-eq (get status (unwrap-panic expense-data)) EXPENSE-STATUS-PENDING) ERR-ALREADY-APPROVED)

      (let ((new-status (if approved EXPENSE-STATUS-APPROVED EXPENSE-STATUS-REJECTED)))
        ;; Update expense status
        (map-set project-expenses
          { expense-id: expense-id }
          (merge (unwrap-panic expense-data) {
            status: new-status,
            approved-by: (some tx-sender),
            approval-date: (some block-height),
            rejection-reason: rejection-reason
          })
        )

        ;; If approved, update budget allocations
        (if approved
          (begin
            (update-budget-spent (get budget-id (unwrap-panic expense-data)) (get category (unwrap-panic expense-data)) (get amount (unwrap-panic expense-data)))
            (log-financial-action
              (get project-id (unwrap-panic budget-data))
              "EXPENSE-APPROVED"
              (get amount (unwrap-panic expense-data))
              "Expense approved"
              (some (get budget-id (unwrap-panic expense-data)))
              (some expense-id)
              none
            )
          )
          (log-financial-action
            (get project-id (unwrap-panic budget-data))
            "EXPENSE-REJECTED"
            (get amount (unwrap-panic expense-data))
            "Expense rejected"
            (some (get budget-id (unwrap-panic expense-data)))
            (some expense-id)
            none
          )
        )
        (ok true)
      )
    )
  )
)

;; Process payment
(define-public (process-payment
  (expense-id uint)
  (payment-method (string-ascii 100))
  (transaction-hash (string-ascii 64))
  (confirmation-number (string-ascii 100))
  (notes (string-ascii 500))
)
  (let (
    (payment-id (+ (var-get payment-counter) u1))
    (expense-data (map-get? project-expenses { expense-id: expense-id }))
  )
    (asserts! (is-some expense-data) ERR-EXPENSE-NOT-FOUND)
    (asserts! (is-eq (get status (unwrap-panic expense-data)) EXPENSE-STATUS-APPROVED) ERR-INVALID-STATUS)

    (let ((budget-data (map-get? project-budgets { budget-id: (get budget-id (unwrap-panic expense-data)) })))
      (asserts! (is-some budget-data) ERR-BUDGET-NOT-FOUND)
      (asserts! (can-manage-budget (get project-id (unwrap-panic budget-data))) ERR-NOT-AUTHORIZED)
      (asserts! (> (len payment-method) u0) ERR-INVALID-INPUT)

      ;; Create payment record
      (map-set expense-payments
        { payment-id: payment-id }
        {
          expense-id: expense-id,
          amount: (get amount (unwrap-panic expense-data)),
          payment-date: block-height,
          payment-method: payment-method,
          transaction-hash: transaction-hash,
          status: PAYMENT-STATUS-COMPLETED,
          processed-by: tx-sender,
          confirmation-number: confirmation-number,
          notes: notes
        }
      )

      ;; Update expense status to paid
      (map-set project-expenses
        { expense-id: expense-id }
        (merge (unwrap-panic expense-data) { status: EXPENSE-STATUS-PAID })
      )

      (var-set payment-counter payment-id)

      ;; Log audit trail
      (log-financial-action
        (get project-id (unwrap-panic budget-data))
        "PAYMENT-PROCESSED"
        (get amount (unwrap-panic expense-data))
        "Payment processed"
        (some (get budget-id (unwrap-panic expense-data)))
        (some expense-id)
        (some payment-id)
      )
      (ok payment-id)
    )
  )
)

;; Generate cost analysis
(define-public (generate-cost-analysis (project-id (string-ascii 50)))
  (begin
    (asserts! (can-view-finances project-id) ERR-NOT-AUTHORIZED)

    ;; This is a simplified analysis - in practice, you'd calculate from all project data
    (map-set cost-analysis
      { project-id: project-id, analysis-date: block-height }
      {
        total-planned-cost: u0, ;; Would calculate from budgets
        total-actual-cost: u0,  ;; Would calculate from expenses
        cost-variance: 0,       ;; Difference between planned and actual
        cost-variance-percentage: 0,
        budget-utilization: u0, ;; Percentage of budget used
        cost-per-milestone: u0, ;; Average cost per milestone
        efficiency-rating: u5,  ;; 1-10 scale
        projected-final-cost: u0,
        analysis-notes: "Cost analysis generated"
      }
    )

    ;; Log audit trail
    (log-financial-action project-id "ANALYSIS-GENERATED" u0 "Cost analysis generated" none none none)
    (ok true)
  )
)

;; Grant financial permissions
(define-public (grant-financial-permission
  (project-id (string-ascii 50))
  (user principal)
  (can-view bool)
  (can-submit bool)
  (can-approve bool)
  (can-manage bool)
)
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)

    (map-set financial-permissions
      { project-id: project-id, user: user }
      { can-view: can-view, can-submit: can-submit, can-approve: can-approve, can-manage: can-manage }
    )
    (ok true)
  )
)

;; Private helper function to update budget spent amounts
(define-private (update-budget-spent (budget-id uint) (category (string-ascii 100)) (amount uint))
  (let (
    (budget-data (map-get? project-budgets { budget-id: budget-id }))
    (category-data (map-get? budget-categories { budget-id: budget-id, category: category }))
  )
    (match budget-data
      budget (match category-data
        cat-data (begin
          ;; Update category spent amount
          (map-set budget-categories
            { budget-id: budget-id, category: category }
            (merge cat-data {
              spent-amount: (+ (get spent-amount cat-data) amount),
              remaining-amount: (- (get remaining-amount cat-data) amount)
            })
          )
          ;; Update total budget spent amount
          (map-set project-budgets
            { budget-id: budget-id }
            (merge budget {
              spent-budget: (+ (get spent-budget budget) amount),
              remaining-budget: (- (get remaining-budget budget) amount),
              last-updated: block-height
            })
          )
          true
        )
        false
      )
      false
    )
  )
)

;; Private helper function to log financial actions
(define-private (log-financial-action
  (project-id (string-ascii 50))
  (action (string-ascii 100))
  (amount uint)
  (details (string-ascii 500))
  (affected-budget (optional uint))
  (affected-expense (optional uint))
  (affected-payment (optional uint))
)
  (map-set audit-log
    { project-id: project-id, timestamp: block-height }
    {
      action: action,
      performed-by: tx-sender,
      amount: amount,
      details: details,
      affected-budget: affected-budget,
      affected-expense: affected-expense,
      affected-payment: affected-payment
    }
  )
)

;; Read-only Functions

;; Get project budget
(define-read-only (get-project-budget (budget-id uint))
  (let ((budget-data (map-get? project-budgets { budget-id: budget-id })))
    (match budget-data
      budget (begin
        (asserts! (can-view-finances (get project-id budget)) ERR-NOT-AUTHORIZED)
        (ok (some budget))
      )
      (ok none)
    )
  )
)

;; Get budget category
(define-read-only (get-budget-category (budget-id uint) (category (string-ascii 100)))
  (ok (map-get? budget-categories { budget-id: budget-id, category: category }))
)

;; Get expense details
(define-read-only (get-expense (expense-id uint))
  (ok (map-get? project-expenses { expense-id: expense-id }))
)

;; Get payment details
(define-read-only (get-payment (payment-id uint))
  (ok (map-get? expense-payments { payment-id: payment-id }))
)

;; Get cost analysis
(define-read-only (get-cost-analysis (project-id (string-ascii 50)) (analysis-date uint))
  (begin
    (asserts! (can-view-finances project-id) ERR-NOT-AUTHORIZED)
    (ok (map-get? cost-analysis { project-id: project-id, analysis-date: analysis-date }))
  )
)

;; Get audit log entry
(define-read-only (get-audit-log (project-id (string-ascii 50)) (timestamp uint))
  (begin
    (asserts! (can-view-finances project-id) ERR-NOT-AUTHORIZED)
    (ok (map-get? audit-log { project-id: project-id, timestamp: timestamp }))
  )
)

;; Get counters
(define-read-only (get-budget-count)
  (ok (var-get budget-counter))
)

(define-read-only (get-expense-count)
  (ok (var-get expense-counter))
)

(define-read-only (get-payment-count)
  (ok (var-get payment-counter))
)
