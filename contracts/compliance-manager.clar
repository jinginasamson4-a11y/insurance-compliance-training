
(define-constant ERR_UNAUTHORIZED u401)
(define-constant ERR_COURSE_NOT_FOUND u402)
(define-constant ERR_INVALID_SCORE u403)
(define-constant ERR_ALREADY_ENROLLED u404)
(define-constant ERR_NOT_COMPLETED u405)

(define-map training-courses
  { course-id: uint }
  {
    provider: principal,
    name: (string-ascii 100),
    description: (string-ascii 256),
    category: (string-ascii 50),
    required-score: uint,
    credit-hours: uint,
    created-at: uint,
    updated-at: uint
  }
)

(define-map student-enrollments
  { course-id: uint, student: principal }
  {
    enrolled: bool,
    progress-percentage: uint,
    quiz-score: uint,
    passed: bool,
    completion-date: uint,
    credit-earned: uint
  }
)

(define-map regulatory-updates
  { update-id: uint }
  {
    course-id: uint,
    update-content: (string-ascii 256),
    effective-date: uint,
    provider: principal
  }
)

(define-map certifications
  { student: principal, course-id: uint }
  {
    certified: bool,
    certification-date: uint,
    expiry-date: uint,
    renewal-required: bool
  }
)

(define-data-var next-course-id uint u1)
(define-data-var next-update-id uint u1)
(define-data-var total-students-certified uint u0)

(define-public (create-course
  (name (string-ascii 100))
  (description (string-ascii 256))
  (category (string-ascii 50))
  (required-score uint)
  (credit-hours uint))
  (if (and (> required-score u0) (<= required-score u100) (> credit-hours u0))
    (let ((course-id (var-get next-course-id)))
      (begin
        (map-set training-courses
          { course-id: course-id }
          {
            provider: tx-sender,
            name: name,
            description: description,
            category: category,
            required-score: required-score,
            credit-hours: credit-hours,
            created-at: burn-block-height,
            updated-at: burn-block-height
          }
        )
        (var-set next-course-id (+ course-id u1))
        (ok course-id)
      )
    )
    (err ERR_INVALID_SCORE)
  )
)

(define-public (enroll-student (course-id uint))
  (match (map-get? training-courses { course-id: course-id })
    course (begin
      (map-set student-enrollments
        { course-id: course-id, student: tx-sender }
        {
          enrolled: true,
          progress-percentage: u0,
          quiz-score: u0,
          passed: false,
          completion-date: u0,
          credit-earned: u0
        }
      )
      (ok true)
    )
    (err ERR_COURSE_NOT_FOUND)
  )
)

(define-public (record-quiz-result
  (course-id uint)
  (score uint))
  (if (<= score u100)
    (match (map-get? student-enrollments { course-id: course-id, student: tx-sender })
      enrollment (match (map-get? training-courses { course-id: course-id })
        course (let ((passed (>= score (get required-score course))))
          (begin
            (map-set student-enrollments
              { course-id: course-id, student: tx-sender }
              (merge enrollment { quiz-score: score, passed: passed, progress-percentage: u100 })
            )
            (ok passed)
          )
        )
        (err ERR_COURSE_NOT_FOUND)
      )
      (err ERR_NOT_COMPLETED)
    )
    (err ERR_INVALID_SCORE)
  )
)

(define-public (issue-certification
  (course-id uint)
  (expiry-years uint))
  (match (map-get? student-enrollments { course-id: course-id, student: tx-sender })
    enrollment (if (get passed enrollment)
      (let ((expiry (+ burn-block-height (* expiry-years u52560))))
        (begin
          (map-set certifications
            { student: tx-sender, course-id: course-id }
            {
              certified: true,
              certification-date: burn-block-height,
              expiry-date: expiry,
              renewal-required: false
            }
          )
          (map-set student-enrollments
            { course-id: course-id, student: tx-sender }
            (merge enrollment { completion-date: burn-block-height, credit-earned: (default-to u0 (get credit-hours (map-get? training-courses { course-id: course-id }))) })
          )
          (var-set total-students-certified (+ (var-get total-students-certified) u1))
          (ok true)
        )
      )
      (err ERR_NOT_COMPLETED)
    )
    (err ERR_NOT_COMPLETED)
  )
)

(define-public (publish-regulatory-update
  (course-id uint)
  (update-content (string-ascii 256)))
  (match (map-get? training-courses { course-id: course-id })
    course (if (is-eq (get provider course) tx-sender)
      (let ((update-id (var-get next-update-id)))
        (begin
          (map-set regulatory-updates
            { update-id: update-id }
            {
              course-id: course-id,
              update-content: update-content,
              effective-date: burn-block-height,
              provider: tx-sender
            }
          )
          (var-set next-update-id (+ update-id u1))
          (ok update-id)
        )
      )
      (err ERR_UNAUTHORIZED)
    )
    (err ERR_COURSE_NOT_FOUND)
  )
)

(define-read-only (get-course (course-id uint))
  (map-get? training-courses { course-id: course-id })
)

(define-read-only (get-enrollment (course-id uint) (student principal))
  (map-get? student-enrollments { course-id: course-id, student: student })
)

(define-read-only (get-certification (student principal) (course-id uint))
  (map-get? certifications { student: student, course-id: course-id })
)

(define-read-only (get-total-certified)
  (var-get total-students-certified)
)

