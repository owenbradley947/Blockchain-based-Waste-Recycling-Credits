(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u1001))
(define-constant ERR_INVALID_AMOUNT (err u1002))
(define-constant ERR_INSUFFICIENT_BALANCE (err u1003))
(define-constant ERR_INVALID_WASTE_TYPE (err u1004))
(define-constant ERR_REWARD_NOT_FOUND (err u1005))
(define-constant ERR_INSUFFICIENT_CREDITS (err u1006))
(define-constant ERR_VALIDATOR_NOT_FOUND (err u1007))
(define-constant ERR_INVALID_VALIDATOR (err u1008))
(define-constant ERR_ALREADY_VALIDATED (err u1009))
(define-constant ERR_INVALID_CARBON_RATE (err u1010))
(define-constant ERR_CARBON_DATA_NOT_FOUND (err u1011))
(define-constant ERR_INSUFFICIENT_ALLOWANCE (err u1012))

(define-data-var contract-owner principal CONTRACT_OWNER)
(define-data-var total-credits-issued uint u0)
(define-data-var next-transaction-id uint u1)
(define-data-var total-carbon-saved uint u0)

(define-map user-balances
    principal
    uint
)
(define-map allowances
    {
        owner: principal,
        spender: principal,
    }
    uint
)
(define-map waste-types
    uint
    {
        name: (string-ascii 50),
        credits-per-kg: uint,
        active: bool,
    }
)
(define-map carbon-footprint-rates
    uint
    {
        waste-type-id: uint,
        co2-saved-per-kg: uint,
        active: bool,
    }
)
(define-map user-carbon-savings
    principal
    {
        total-co2-saved: uint,
        recycling-count: uint,
        last-updated: uint,
    }
)
(define-map validators
    principal
    {
        active: bool,
        validation-count: uint,
    }
)
(define-map recycling-transactions
    uint
    {
        user: principal,
        waste-type: uint,
        amount-kg: uint,
        credits-earned: uint,
        validator: principal,
        validated: bool,
        timestamp: uint,
    }
)
(define-map rewards
    uint
    {
        name: (string-ascii 100),
        description: (string-ascii 200),
        credits-required: uint,
        available-quantity: uint,
        active: bool,
    }
)
(define-map reward-redemptions
    {
        user: principal,
        reward-id: uint,
        timestamp: uint,
    }
    {
        quantity: uint,
        credits-spent: uint,
    }
)

(define-read-only (get-contract-owner)
    (var-get contract-owner)
)

(define-read-only (get-user-balance (user principal))
    (default-to u0 (map-get? user-balances user))
)

(define-read-only (get-total-credits-issued)
    (var-get total-credits-issued)
)

(define-read-only (get-waste-type (waste-type-id uint))
    (map-get? waste-types waste-type-id)
)

(define-read-only (get-validator-info (validator principal))
    (map-get? validators validator)
)

(define-read-only (get-recycling-transaction (transaction-id uint))
    (map-get? recycling-transactions transaction-id)
)

(define-read-only (get-reward (reward-id uint))
    (map-get? rewards reward-id)
)

(define-read-only (get-user-redemption
        (user principal)
        (reward-id uint)
        (timestamp uint)
    )
    (map-get? reward-redemptions {
        user: user,
        reward-id: reward-id,
        timestamp: timestamp,
    })
)

;; Carbon footprint tracking read-only functions
(define-read-only (get-total-carbon-saved)
    (var-get total-carbon-saved)
)

(define-read-only (get-carbon-rate (waste-type-id uint))
    (map-get? carbon-footprint-rates waste-type-id)
)

(define-read-only (get-user-carbon-data (user principal))
    (map-get? user-carbon-savings user)
)

(define-read-only (calculate-carbon-savings
        (waste-type-id uint)
        (amount-kg uint)
    )
    (match (map-get? carbon-footprint-rates waste-type-id)
        carbon-rate (if (get active carbon-rate)
            (ok (* amount-kg (get co2-saved-per-kg carbon-rate)))
            ERR_INVALID_CARBON_RATE
        )
        ERR_CARBON_DATA_NOT_FOUND
    )
)

(define-read-only (get-allowance
        (owner principal)
        (spender principal)
    )
    (default-to u0
        (map-get? allowances {
            owner: owner,
            spender: spender,
        })
    )
)

(define-private (is-contract-owner (user principal))
    (is-eq user (var-get contract-owner))
)

(define-private (is-validator (user principal))
    (match (map-get? validators user)
        validator (get active validator)
        false
    )
)

(define-public (transfer-ownership (new-owner principal))
    (begin
        (asserts! (is-contract-owner tx-sender) ERR_UNAUTHORIZED)
        (var-set contract-owner new-owner)
        (ok true)
    )
)

(define-public (add-waste-type
        (waste-type-id uint)
        (name (string-ascii 50))
        (credits-per-kg uint)
    )
    (begin
        (asserts! (is-contract-owner tx-sender) ERR_UNAUTHORIZED)
        (asserts! (> credits-per-kg u0) ERR_INVALID_AMOUNT)
        (map-set waste-types waste-type-id {
            name: name,
            credits-per-kg: credits-per-kg,
            active: true,
        })
        (ok true)
    )
)

(define-public (update-waste-type-status
        (waste-type-id uint)
        (active bool)
    )
    (begin
        (asserts! (is-contract-owner tx-sender) ERR_UNAUTHORIZED)
        (asserts! (is-some (map-get? waste-types waste-type-id))
            ERR_INVALID_WASTE_TYPE
        )
        (map-set waste-types waste-type-id
            (merge (unwrap-panic (map-get? waste-types waste-type-id)) { active: active })
        )
        (ok true)
    )
)

(define-public (add-validator (validator-address principal))
    (begin
        (asserts! (is-contract-owner tx-sender) ERR_UNAUTHORIZED)
        (map-set validators validator-address {
            active: true,
            validation-count: u0,
        })
        (ok true)
    )
)

(define-public (deactivate-validator (validator-address principal))
    (begin
        (asserts! (is-contract-owner tx-sender) ERR_UNAUTHORIZED)
        (asserts! (is-some (map-get? validators validator-address))
            ERR_VALIDATOR_NOT_FOUND
        )
        (map-set validators validator-address
            (merge (unwrap-panic (map-get? validators validator-address)) { active: false })
        )
        (ok true)
    )
)

(define-public (submit-recycling
        (waste-type-id uint)
        (amount-kg uint)
    )
    (let (
            (transaction-id (var-get next-transaction-id))
            (waste-info (unwrap! (map-get? waste-types waste-type-id) ERR_INVALID_WASTE_TYPE))
            (current-block burn-block-height)
        )
        (asserts! (get active waste-info) ERR_INVALID_WASTE_TYPE)
        (asserts! (> amount-kg u0) ERR_INVALID_AMOUNT)
        (map-set recycling-transactions transaction-id {
            user: tx-sender,
            waste-type: waste-type-id,
            amount-kg: amount-kg,
            credits-earned: (* amount-kg (get credits-per-kg waste-info)),
            validator: CONTRACT_OWNER,
            validated: false,
            timestamp: current-block,
        })
        (var-set next-transaction-id (+ transaction-id u1))
        (ok transaction-id)
    )
)

(define-public (validate-recycling (transaction-id uint))
    (let (
            (transaction (unwrap! (map-get? recycling-transactions transaction-id)
                ERR_INVALID_AMOUNT
            ))
            (validator-info (unwrap! (map-get? validators tx-sender) ERR_INVALID_VALIDATOR))
        )
        (asserts! (get active validator-info) ERR_INVALID_VALIDATOR)
        (asserts! (not (get validated transaction)) ERR_ALREADY_VALIDATED)
        (let (
                (user (get user transaction))
                (credits-to-award (get credits-earned transaction))
                (current-balance (get-user-balance user))
            )
            (map-set recycling-transactions transaction-id
                (merge transaction {
                    validated: true,
                    validator: tx-sender,
                })
            )
            (map-set user-balances user (+ current-balance credits-to-award))
            (map-set validators tx-sender
                (merge validator-info { validation-count: (+ (get validation-count validator-info) u1) })
            )
            (var-set total-credits-issued
                (+ (var-get total-credits-issued) credits-to-award)
            )
            (ok credits-to-award)
        )
    )
)

(define-public (transfer-credits
        (recipient principal)
        (amount uint)
    )
    (let (
            (sender-balance (get-user-balance tx-sender))
            (recipient-balance (get-user-balance recipient))
        )
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (asserts! (>= sender-balance amount) ERR_INSUFFICIENT_BALANCE)
        (map-set user-balances tx-sender (- sender-balance amount))
        (map-set user-balances recipient (+ recipient-balance amount))
        (ok true)
    )
)

(define-public (approve
        (spender principal)
        (amount uint)
    )
    (begin
        (map-set allowances {
            owner: tx-sender,
            spender: spender,
        }
            amount
        )
        (ok true)
    )
)

(define-public (increase-allowance
        (spender principal)
        (delta uint)
    )
    (let ((current (default-to u0
            (map-get? allowances {
                owner: tx-sender,
                spender: spender,
            })
        )))
        (asserts! (> delta u0) ERR_INVALID_AMOUNT)
        (map-set allowances {
            owner: tx-sender,
            spender: spender,
        }
            (+ current delta)
        )
        (ok true)
    )
)

(define-public (decrease-allowance
        (spender principal)
        (delta uint)
    )
    (let ((current (default-to u0
            (map-get? allowances {
                owner: tx-sender,
                spender: spender,
            })
        )))
        (asserts! (> delta u0) ERR_INVALID_AMOUNT)
        (map-set allowances {
            owner: tx-sender,
            spender: spender,
        }
            (if (> current delta)
                (- current delta)
                u0
            ))
        (ok true)
    )
)

(define-public (transfer-from
        (owner principal)
        (recipient principal)
        (amount uint)
    )
    (let (
            (owner-balance (get-user-balance owner))
            (recipient-balance (get-user-balance recipient))
            (current-allowance (default-to u0
                (map-get? allowances {
                    owner: owner,
                    spender: tx-sender,
                })
            ))
        )
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (asserts! (>= owner-balance amount) ERR_INSUFFICIENT_BALANCE)
        (asserts! (>= current-allowance amount) ERR_INSUFFICIENT_ALLOWANCE)
        (map-set user-balances owner (- owner-balance amount))
        (map-set user-balances recipient (+ recipient-balance amount))
        (map-set allowances {
            owner: owner,
            spender: tx-sender,
        }
            (- current-allowance amount)
        )
        (ok true)
    )
)

(define-public (add-reward
        (reward-id uint)
        (name (string-ascii 100))
        (description (string-ascii 200))
        (credits-required uint)
        (quantity uint)
    )
    (begin
        (asserts! (is-contract-owner tx-sender) ERR_UNAUTHORIZED)
        (asserts! (> credits-required u0) ERR_INVALID_AMOUNT)
        (asserts! (> quantity u0) ERR_INVALID_AMOUNT)
        (map-set rewards reward-id {
            name: name,
            description: description,
            credits-required: credits-required,
            available-quantity: quantity,
            active: true,
        })
        (ok true)
    )
)

(define-public (update-reward-status
        (reward-id uint)
        (active bool)
    )
    (begin
        (asserts! (is-contract-owner tx-sender) ERR_UNAUTHORIZED)
        (asserts! (is-some (map-get? rewards reward-id)) ERR_REWARD_NOT_FOUND)
        (map-set rewards reward-id
            (merge (unwrap-panic (map-get? rewards reward-id)) { active: active })
        )
        (ok true)
    )
)

(define-public (redeem-reward
        (reward-id uint)
        (quantity uint)
    )
    (let (
            (reward (unwrap! (map-get? rewards reward-id) ERR_REWARD_NOT_FOUND))
            (user-balance (get-user-balance tx-sender))
            (total-credits-needed (* (get credits-required reward) quantity))
            (current-block burn-block-height)
        )
        (asserts! (get active reward) ERR_REWARD_NOT_FOUND)
        (asserts! (> quantity u0) ERR_INVALID_AMOUNT)
        (asserts! (>= (get available-quantity reward) quantity)
            ERR_INVALID_AMOUNT
        )
        (asserts! (>= user-balance total-credits-needed) ERR_INSUFFICIENT_CREDITS)
        (map-set user-balances tx-sender (- user-balance total-credits-needed))
        (map-set rewards reward-id
            (merge reward { available-quantity: (- (get available-quantity reward) quantity) })
        )
        (map-set reward-redemptions {
            user: tx-sender,
            reward-id: reward-id,
            timestamp: current-block,
        } {
            quantity: quantity,
            credits-spent: total-credits-needed,
        })
        (ok true)
    )
)

(define-public (mint-credits
        (recipient principal)
        (amount uint)
    )
    (begin
        (asserts! (is-contract-owner tx-sender) ERR_UNAUTHORIZED)
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (let ((current-balance (get-user-balance recipient)))
            (map-set user-balances recipient (+ current-balance amount))
            (var-set total-credits-issued
                (+ (var-get total-credits-issued) amount)
            )
            (ok true)
        )
    )
)

(define-public (burn-credits (amount uint))
    (let ((user-balance (get-user-balance tx-sender)))
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (asserts! (>= user-balance amount) ERR_INSUFFICIENT_BALANCE)
        (map-set user-balances tx-sender (- user-balance amount))
        (var-set total-credits-issued (- (var-get total-credits-issued) amount))
        (ok true)
    )
)

;; Carbon footprint tracking functions
(define-public (set-carbon-rate
        (waste-type-id uint)
        (co2-saved-per-kg uint)
    )
    (begin
        (asserts! (is-contract-owner tx-sender) ERR_UNAUTHORIZED)
        (asserts! (> co2-saved-per-kg u0) ERR_INVALID_CARBON_RATE)
        (asserts! (is-some (map-get? waste-types waste-type-id))
            ERR_INVALID_WASTE_TYPE
        )
        (map-set carbon-footprint-rates waste-type-id {
            waste-type-id: waste-type-id,
            co2-saved-per-kg: co2-saved-per-kg,
            active: true,
        })
        (ok true)
    )
)

(define-public (update-carbon-rate-status
        (waste-type-id uint)
        (active bool)
    )
    (begin
        (asserts! (is-contract-owner tx-sender) ERR_UNAUTHORIZED)
        (asserts! (is-some (map-get? carbon-footprint-rates waste-type-id))
            ERR_CARBON_DATA_NOT_FOUND
        )
        (map-set carbon-footprint-rates waste-type-id
            (merge (unwrap-panic (map-get? carbon-footprint-rates waste-type-id)) { active: active })
        )
        (ok true)
    )
)

(define-public (record-carbon-savings
        (waste-type-id uint)
        (amount-kg uint)
    )
    (let (
            (carbon-rate (unwrap! (map-get? carbon-footprint-rates waste-type-id)
                ERR_CARBON_DATA_NOT_FOUND
            ))
            (co2-saved (* amount-kg (get co2-saved-per-kg carbon-rate)))
            (current-user-data (default-to {
                total-co2-saved: u0,
                recycling-count: u0,
                last-updated: u0,
            }
                (map-get? user-carbon-savings tx-sender)
            ))
            (current-block burn-block-height)
        )
        (asserts! (get active carbon-rate) ERR_INVALID_CARBON_RATE)
        (asserts! (> amount-kg u0) ERR_INVALID_AMOUNT)
        (map-set user-carbon-savings tx-sender {
            total-co2-saved: (+ (get total-co2-saved current-user-data) co2-saved),
            recycling-count: (+ (get recycling-count current-user-data) u1),
            last-updated: current-block,
        })
        (var-set total-carbon-saved (+ (var-get total-carbon-saved) co2-saved))
        (ok co2-saved)
    )
)

(define-public (get-carbon-impact-report (user principal))
    (let (
            (user-data (unwrap! (map-get? user-carbon-savings user)
                ERR_CARBON_DATA_NOT_FOUND
            ))
            (total-global-savings (var-get total-carbon-saved))
        )
        (ok {
            user-co2-saved: (get total-co2-saved user-data),
            user-recycling-count: (get recycling-count user-data),
            last-updated: (get last-updated user-data),
            global-co2-saved: total-global-savings,
            user-percentage: (if (> total-global-savings u0)
                (/ (* (get total-co2-saved user-data) u10000)
                    total-global-savings
                )
                u0
            ),
        })
    )
)
