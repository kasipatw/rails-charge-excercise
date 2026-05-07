# Implementation Plan

## Overview

Upload a CSV file → parse into Charges → tokenize each card → execute each charge via API.
Two background jobs handle the two API steps independently, each backed by a service object.

---

## Current State

- [x] Models: `CsvFile`, `Charge`, `Transaction` with associations and enums
- [x] Routes: nested `csv_files → charges → transactions`
- [x] Controllers + views: list, upload, drill-down to charge and transaction
- [x] `ParseCsvJob`: parses CSV attachment, creates `Charge` rows, enqueues next job
- [ ] Background queue: currently Solid Queue — needs to be Sidekiq
- [ ] `ProcessChargeJob`: stub only — needs to be split into two real jobs
- [ ] API service objects: not yet created

---

## Step 1 — Switch to Sidekiq

**`Gemfile`**
- Remove `gem "solid_queue"`
- Add `gem "sidekiq"`
- Run `bundle install`

**`config/application.rb`**
```ruby
config.active_job.queue_adapter = :sidekiq
```

**`config/sidekiq.yml`** (new file)
```yaml
concurrency: 5
queues:
  - default
  - tokenize
  - charge
```

**`config/initializers/sidekiq.rb`** (new file)
```ruby
Sidekiq.configure_server { |c| c.redis = { url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0") } }
Sidekiq.configure_client { |c| c.redis = { url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0") } }
```

---

## Step 2 — Create Service Objects (stubs)

Services handle the API call only. No ActiveRecord. Jobs own all DB updates.

**`app/services/omise/token_service.rb`**
```ruby
module Omise
  class TokenService
    Result = Struct.new(:token, :response, :success?, keyword_init: true)

    def self.call(charge)
      # TODO: POST to Omise tokenization endpoint with charge card data
      # Returns Result with token string and raw API response hash
      raise NotImplementedError, "Omise::TokenService not implemented"
    end
  end
end
```

**`app/services/omise/charge_service.rb`**
```ruby
module Omise
  class ChargeService
    Result = Struct.new(:response, :success?, keyword_init: true)

    def self.call(token, charge)
      # TODO: POST to Omise charge endpoint with token, amount, currency
      # Returns Result with raw API response hash and success flag
      raise NotImplementedError, "Omise::ChargeService not implemented"
    end
  end
end
```

---

## Step 3 — Split ProcessChargeJob into Two Jobs

Delete `app/jobs/process_charge_job.rb`.

**`app/jobs/tokenize_card_job.rb`** (new)
```ruby
class TokenizeCardJob < ApplicationJob
  queue_as :tokenize

  def perform(charge_id)
    charge = Charge.find(charge_id)
    charge.update!(status: :processing)
    transaction = charge.transactions.create!(status: :pending)

    result = Omise::TokenService.call(charge)
    transaction.update!(token: result.token, api_token_resp: result.response)

    ExecuteChargeJob.perform_later(charge.id, transaction.id)
  rescue => e
    transaction&.update!(status: :failed)
    charge&.update!(status: :failed)
    raise
  end
end
```

**`app/jobs/execute_charge_job.rb`** (new)
```ruby
class ExecuteChargeJob < ApplicationJob
  queue_as :charge

  def perform(charge_id, transaction_id)
    charge = Charge.find(charge_id)
    transaction = Transaction.find(transaction_id)

    result = Omise::ChargeService.call(transaction.token, charge)
    status = result.success? ? :succeeded : :failed

    transaction.update!(api_charge_resp: result.response, status: status)
    charge.update!(status: status)
  rescue => e
    transaction&.update!(status: :failed)
    charge&.update!(status: :failed)
    raise
  end
end
```

---

## Step 4 — Update ParseCsvJob

Change the last line of `ParseCsvJob#perform` to enqueue the new job:

```ruby
# Before
charge_ids.each { |id| ProcessChargeJob.perform_later(id) }

# After
charge_ids.each { |id| TokenizeCardJob.perform_later(id) }
```

---

## Step 5 — Implement API Calls (deferred)

When the Omise API credentials are ready, implement the two services:

- `Omise::TokenService.call(charge)` — POST card data to Omise token endpoint
- `Omise::ChargeService.call(token, charge)` — POST token + amount to Omise charge endpoint

Use `charge.skey` as the API secret key for authentication.

---

## Job Flow Summary

```
Upload CSV
  └─ ParseCsvJob
       ├─ CsvFile status: pending → parsing → parsed
       ├─ Creates Charge rows (status: pending)
       └─ TokenizeCardJob (per charge)
            ├─ Charge status: pending → processing
            ├─ Transaction created (status: pending)
            ├─ Omise::TokenService → stores token + api_token_resp
            └─ ExecuteChargeJob
                 ├─ Omise::ChargeService → stores api_charge_resp
                 ├─ Transaction status: pending → succeeded | failed
                 └─ Charge status: processing → succeeded | failed
```

---

## Verification Checklist

- [ ] `bundle install` succeeds with sidekiq gem
- [ ] `bin/rails routes` lists all routes correctly
- [ ] Redis running locally (`redis-server`)
- [ ] Sidekiq starts: `bundle exec sidekiq -C config/sidekiq.yml`
- [ ] Upload CSV → Sidekiq logs show `TokenizeCardJob` enqueued per charge row
- [ ] `TokenizeCardJob` raises `NotImplementedError` (confirms wiring, services called correctly)
- [ ] Charge and Transaction records created with expected statuses in DB
