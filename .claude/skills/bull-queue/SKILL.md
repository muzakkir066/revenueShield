# Skill — BullMQ Queue + Job

## When to use
Any async / retriable work: syncs, emails, webhooks, long tasks.

## Create queue
```ts
BullModule.registerQueue({ name: '<queue-name>' })
```

## Processor
```ts
@Processor('<queue-name>')
export class FeatureProcessor extends WorkerHost {
  async process(job: Job<JobData>) {
    switch (job.name) {
      case 'do-thing': return this.doThing(job.data);
    }
  }
}
```

## Enqueue
```ts
await this.queue.add('do-thing', { restaurantId }, {
  attempts: 5,
  backoff: { type: 'exponential', delay: 1000 },
});
```

## Rules
- Jobs must be idempotent (may run multiple times)
- Don't store large payloads — use IDs, re-fetch
- Always configure retries
- On permanent failure → FailedJob table + notify
