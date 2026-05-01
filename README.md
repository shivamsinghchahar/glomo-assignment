# Simplified Banking System API

A Rails 8.1 REST API for user authentication, balance retrieval, and fund deposits.

## Setup

```bash
# Install dependencies
bundle install

# Set up database
bin/rails db:create db:migrate db:seed

# Run tests
bundle exec rspec
```

## API Endpoints

### Authenticate (Login)
```bash
curl -X POST http://localhost:3000/api/v1/session \
  -H "Content-Type: application/json" \
  -d '{"session": {"email": "alice@example.com", "pin": "1234"}}'
```

**Response (201):**
```json
{"data": {"token": "eyJhbGciOiJIUzI1NiJ9..."}}
```

### Get Balance
```bash
curl http://localhost:3000/api/v1/balance \
  -H "Authorization: Bearer <token>"
```

**Response (200):**
```json
{"data": {"balance": "1000.00"}}
```

### Deposit Funds
```bash
curl -X POST http://localhost:3000/api/v1/deposit \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <token>" \
  -d '{"deposit": {"amount": 50.00}}'
```

**Response (200):**
```json
{"data": {"balance": "1050.00"}}
```

## Seed Data

| User  | Email               | PIN  | Balance |
|-------|---------------------|------|---------|
| Alice | alice@example.com   | 1234 | 1000.00 |
| Bob   | bob@example.com     | 5678 | 500.00  |

## Test

```bash
bundle exec rspec
```

## Lint

```bash
bundle exec rubocop
```
