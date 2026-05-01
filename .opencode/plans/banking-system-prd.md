# Phased PRD: Simplified Banking System (REST APIs)

## 1. Executive Summary

**Problem**: Build a simplified banking system with REST APIs for user authentication, balance retrieval, and fund deposits — as a take-home assignment to demonstrate problem-solving, code structure, and technical decision-making.

**Proposed Solution**: A Rails 8.1 API application backed by PostgreSQL, implementing JWT-based authentication, BCrypt PIN hashing, and service objects for business logic. Each phase follows strict TDD with RSpec.

**Success Criteria**:
- All three endpoints (login, balance, deposit) return correct responses with proper error handling
- 100% test coverage on models, services, and request specs
- Database pre-seeded with Alice (balance: 1000) and Bob (balance: 500)
- Runnable locally with `bin/setup` or documented steps
- Zero Rubocop offenses, all tests passing

---

## 2. User Experience & Functionality

### User Personas
- **API Consumer**: Developer or client application interacting with banking endpoints via HTTP requests

### User Stories

#### Story 1: Authenticate User
**As an** API consumer, **I want to** login with email and PIN **so that** I receive an authentication token for subsequent requests.

**Acceptance Criteria**:
- POST `/api/v1/sessions` with valid email + PIN returns 201 with JWT token
- Invalid email returns 401 with `{ "error": "Invalid email or PIN" }`
- Invalid PIN returns 401 with `{ "error": "Invalid email or PIN" }`
- Missing email or PIN returns 422 via Rails strong params validation
- Database errors return 500 with `{ "error": "Internal server error" }`

#### Story 2: Retrieve Balance
**As an** authenticated user, **I want to** check my current balance **so that** I know my account status.

**Acceptance Criteria**:
- GET `/api/v1/balance` with valid JWT returns 200 with `{ "data": { "balance": "1000.00" } }`
- Missing or invalid JWT returns 401
- Database errors return 500

#### Story 3: Deposit Funds
**As an** authenticated user, **I want to** deposit funds into my account **so that** my balance increases.

**Acceptance Criteria**:
- POST `/api/v1/deposits` with valid amount returns 200 with updated balance
- Non-positive amount (0, negative) returns 422 with `{ "error": "Deposit amount must be greater than zero" }`
- Missing amount returns 422
- Missing or invalid JWT returns 401
- Database errors return 500

### Non-Goals
- Withdrawals or transfers (out of scope)
- Transaction history / audit logs
- Frontend / UI
- Rate limiting or advanced security features
- Multi-currency support

---

## 3. Technical Specifications

### Architecture Overview

```
┌─────────────┐     ┌──────────────────┐     ┌──────────────┐
│   Client    │────▶│  Rails 8.1 API   │────▶│ PostgreSQL   │
│  (HTTP)     │◀────│  Controllers     │◀────│  Database    │
└─────────────┘     │       │          │     └──────────────┘
                    │       ▼          │
                    │  Service Objects │
                    │  (Auth, Deposit) │
                    └──────────────────┘
```

### Tech Stack
| Component | Choice | Rationale |
|-----------|--------|-----------|
| Framework | Rails 8.1.3 | Already scaffolded, familiar |
| Database | PostgreSQL 15+ | Existing config, robust |
| Auth | JWT (`jwt` gem) | Stateless, API-friendly |
| PIN Hashing | BCrypt (`bcrypt` gem) | Industry standard |
| Testing | RSpec + FactoryBot | Rails testing skill patterns |
| Linting | Rubocop (existing) | Already configured |

### Database Schema

**Migration: `CreateUsers`**
```ruby
create_table :users, id: :uuid do |t|
  t.string :email, null: false
  t.string :pin_digest, null: false
  t.decimal :balance, precision: 12, scale: 2, default: 0, null: false
  t.timestamps
end

add_index :users, :email, unique: true
```

### Model: `User`

```ruby
class User < ApplicationRecord
  has_secure_password :pin, validations: false

  normalizes :email, with: -> email { email.strip.downcase }

  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :pin, presence: true, length: { is: 4 }
  validates :balance, numericality: { greater_than_or_equal_to: 0 }
end
```

### Service Objects

#### `AuthService`
Handles login logic: find user by email, verify PIN, generate JWT.

```ruby
class AuthService
  class AuthenticationError < StandardError; end

  def initialize(email:, pin:)
    @email = email
    @pin = pin
  end

  def call
    user = User.find_by(email: email.downcase)
    raise AuthenticationError, "Invalid email or PIN" unless user&.authenticate(pin)
    { token: generate_token(user), user: user }
  end

  private

  attr_reader :email, :pin

  def generate_token(user)
    payload = { sub: user.id, exp: 24.hours.from_now.to_i }
    JWT.encode(payload, Rails.application.credentials.secret_key_base, "HS256")
  end
end
```

#### `DepositService`
Handles deposit logic: validate amount, update balance atomically.

```ruby
class DepositService
  class InvalidAmountError < StandardError; end

  def initialize(user:, amount:)
    @user = user
    @amount = amount
  end

  def call
    raise InvalidAmountError, "Deposit amount must be greater than zero" unless amount.to_d > 0

    user.transaction do
      user.balance += amount.to_d
      user.save!
    end

    user
  end

  private

  attr_reader :user, :amount
end
```

### Controllers

#### `Api::V1::SessionsController`
```ruby
class Api::V1::SessionsController < Api::V1::BaseController
  def create
    result = AuthService.call(email: session_params[:email], pin: session_params[:pin])
    render json: { data: { token: result[:token] } }, status: :created
  rescue AuthService::AuthenticationError => e
    render json: { error: e.message }, status: :unauthorized
  end

  private

  def session_params
    params.require(:session).permit(:email, :pin)
  rescue ActionController::ParameterMissing
    raise ActionController::ParameterMissing, "Missing email or PIN"
  end
end
```

#### `Api::V1::BalanceController`
```ruby
class Api::V1::BalanceController < Api::V1::BaseController
  before_action :authenticate_user

  def show
    render json: { data: { balance: current_user.balance.to_s("F") } }
  end
end
```

#### `Api::V1::DepositsController`
```ruby
class Api::V1::DepositsController < Api::V1::BaseController
  before_action :authenticate_user

  def create
    user = DepositService.call(user: current_user, amount: deposit_params[:amount])
    render json: { data: { balance: user.balance.to_s("F") } }
  rescue DepositService::InvalidAmountError => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  private

  def deposit_params
    params.require(:deposit).permit(:amount)
  rescue ActionController::ParameterMissing
    raise ActionController::ParameterMissing, "Missing amount"
  end
end
```

#### `Api::V1::BaseController`
Shared authentication and error handling.

```ruby
class Api::V1::BaseController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from JWT::DecodeError, with: :unauthorized
  rescue_from ActionController::ParameterMissing, with: :unprocessable

  private

  def authenticate_user
    token = request.headers["Authorization"]&.split("Bearer ")&.last
    raise JWT::DecodeError, "Missing or invalid token" unless token

    payload = JWT.decode(token, Rails.application.credentials.secret_key_base, true, algorithm: "HS256")[0]
    @current_user = User.find(payload["sub"])
  rescue JWT::DecodeError, ActiveRecord::RecordNotFound
    render json: { error: "Unauthorized" }, status: :unauthorized
  end

  def current_user
    @current_user
  end

  def not_found
    render json: { error: "Not found" }, status: :not_found
  end

  def unprocessable(exception)
    render json: { error: exception.message }, status: :unprocessable_entity
  end
end
```

### Routes

```ruby
namespace :api do
  namespace :v1 do
    resource :session, only: [:create]
    resource :balance, only: [:show]
    resource :deposit, only: [:create]
  end
end
```

### Integration Points
- **PostgreSQL**: Primary data store, connection via `config/database.yml`
- **Rails Credentials**: JWT signing key via `secret_key_base`
- **BCrypt**: PIN hashing via `has_secure_password`

### Security & Privacy
- PINs hashed with BCrypt (cost factor 12 default)
- JWT tokens expire after 24 hours
- Email stored lowercase, indexed for lookup
- Balance uses `decimal` type to avoid floating-point precision issues
- Database transactions for balance updates (atomicity)

---

## 4. Phased Rollout & TDD Plan

Each phase follows strict TDD: **Red → Green → Refactor**. No production code without a failing test first.

### Phase 1: Project Setup & Test Infrastructure
**Goal**: Configure RSpec, FactoryBot, JWT, BCrypt. Establish test infrastructure.

**Tasks**:
1. Add gems: `rspec-rails`, `factory_bot_rails`, `jwt`, `bcrypt`
2. Run `bundle install`
3. Generate RSpec config: `rails generate rspec:install`
4. Configure FactoryBot in `rails_helper.rb`
5. Write first test: verify User model can be created

**Tests to Write**:
- `spec/models/user_spec.rb` — basic creation test

**Success Criteria**:
- `bundle exec rspec` runs with 1 passing test
- `bundle exec rubocop` passes

---

### Phase 2: User Model & Database
**Goal**: Create User model with validations, migrations, and seed data.

**Tasks**:
1. Generate migration for `users` table (uuid, email, pin_digest, balance)
2. Run migration
3. Implement User model with validations
4. Create FactoryBot factory for User
5. Seed Alice and Bob

**Tests to Write** (before implementation):
- `spec/models/user_spec.rb`:
  - validates presence of email
  - validates email format
  - validates email uniqueness
  - validates presence of PIN
  - validates PIN length is 4
  - validates balance >= 0
  - normalizes email to lowercase and stripped
  - authenticates with correct PIN
  - rejects incorrect PIN

**Success Criteria**:
- All model specs pass
- `rails db:seed` creates Alice (1000) and Bob (500)

---

### Phase 3: Authentication Service
**Goal**: Implement `AuthService` with JWT generation and PIN verification.

**Tasks**:
1. Write service specs (failing)
2. Implement `AuthService`
3. Add JWT configuration
4. Test token generation and decoding

**Tests to Write** (before implementation):
- `spec/services/auth_service_spec.rb`:
  - returns token for valid credentials
  - raises AuthenticationError for invalid email
  - raises AuthenticationError for invalid PIN
  - raises AuthenticationError for missing email
  - token contains user ID and expiration

**Success Criteria**:
- All service specs pass
- Token decodes correctly with user ID

---

### Phase 4: Deposit Service
**Goal**: Implement `DepositService` with amount validation and atomic balance updates.

**Tasks**:
1. Write service specs (failing)
2. Implement `DepositService`
3. Test transaction rollback on failure

**Tests to Write** (before implementation):
- `spec/services/deposit_service_spec.rb`:
  - increases balance by deposit amount
  - raises InvalidAmountError for zero amount
  - raises InvalidAmountError for negative amount
  - raises InvalidAmountError for nil amount
  - returns updated user with new balance
  - rolls back on database error

**Success Criteria**:
- All service specs pass
- Balance updates are atomic

---

### Phase 5: API Controllers & Routes
**Goal**: Implement all three endpoints with proper routing and error handling.

**Tasks**:
1. Create `Api::V1::BaseController` with auth concern
2. Implement SessionsController
3. Implement BalanceController
4. Implement DepositsController
5. Configure routes

**Tests to Write** (before implementation):
- `spec/requests/api/v1/sessions_spec.rb`:
  - POST /api/v1/sessions with valid credentials → 201 + token
  - POST with invalid email → 401
  - POST with invalid PIN → 401
  - POST with missing params → 422 (strong params)

- `spec/requests/api/v1/balance_spec.rb`:
  - GET /api/v1/balance with valid token → 200 + balance
  - GET without token → 401
  - GET with invalid token → 401

- `spec/requests/api/v1/deposits_spec.rb`:
  - POST /api/v1/deposits with valid amount → 200 + new balance
  - POST with zero amount → 422
  - POST with negative amount → 422
  - POST without token → 401
  - POST with missing amount → 422 (strong params)

**Success Criteria**:
- All request specs pass
- All endpoints return correct status codes and JSON format

---

### Phase 6: Polish & Documentation
**Goal**: Final cleanup, README, and verification.

**Tasks**:
1. Run full test suite — all green
2. Run Rubocop — zero offenses
3. Write README with setup instructions
4. Verify `rails db:setup` or `bin/setup` works end-to-end
5. Manual API testing with curl commands

**Success Criteria**:
- `bundle exec rspec` — all passing
- `bundle exec rubocop` — clean
- README has clear setup + usage instructions
- All three endpoints work via curl

---

## 5. Risks & Mitigations

| Risk | Impact | Mitigation |
|------|--------|------------|
| PostgreSQL not running locally | Blocks development | Include setup instructions, offer SQLite fallback |
| JWT secret not configured | Auth fails | Use `secret_key_base` from Rails credentials |
| Floating-point balance errors | Data integrity | Use `decimal(12,2)` type, `BigDecimal` in Ruby |
| Test flakiness | Unreliable CI | Use transactions, clean database between tests |

---

## 6. File Structure (Final State)

```
app/
├── controllers/
│   └── api/
│       └── v1/
│           ├── base_controller.rb
│           ├── sessions_controller.rb
│           ├── balance_controller.rb
│           └── deposits_controller.rb
├── models/
│   └── user.rb
└── services/
    ├── auth_service.rb
    └── deposit_service.rb

spec/
├── factories/
│   └── users.rb
├── models/
│   └── user_spec.rb
├── services/
│   ├── auth_service_spec.rb
│   └── deposit_service_spec.rb
└── requests/
    └── api/
        └── v1/
            ├── sessions_spec.rb
            ├── balance_spec.rb
            └── deposits_spec.rb

db/
├── migrate/
│   └── XXX_create_users.rb
└── seeds.rb
```

---

## 7. Definition of Done

- [ ] All 6 phases complete
- [ ] All tests passing (`bundle exec rspec`)
- [ ] Zero Rubocop offenses (`bundle exec rubocop`)
- [ ] Database seeded with Alice and Bob
- [ ] README with setup and usage instructions
- [ ] All three endpoints verified via curl
- [ ] Error cases return correct status codes and messages
- [ ] No TODOs without issue references
