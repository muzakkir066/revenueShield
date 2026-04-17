# Task 02 — Database Schema

## Agent
`database-engineer`

## Prompt
Read `CLAUDE.md`. Initialize Prisma in backend/ with these models:

- Restaurant (id, name, squareMerchantId unique, timestamps)
- Customer (id, squareCustomerId unique, name, email, phone, restaurantId fk)
- Payment (id, squarePaymentId unique, restaurantId fk, customerId fk nullable, amount Int cents, currency default USD, status, riskScore Int default 0)
- Order (id, squareOrderId unique, paymentId fk unique, itemsJson Json, totalAmount Int)
- Dispute (id, squareDisputeId unique, paymentId fk, reason, amount Int, status, timestamps)
- Evidence (id, disputeId fk nullable, paymentId fk, fileUrl nullable, description, type enum RECEIPT/ORDER_ITEMS/CUSTOMER_INFO/TIMESTAMP/OTHER)
- Reservation (INDEPENDENT — id, restaurantId fk, customerName, customerPhone, customerEmail, partySize Int, reservationTime DateTime, tableNumber nullable, status enum, notes nullable)

Add indexes on all FKs + Payment.createdAt + Payment.riskScore + Dispute.status + Reservation.reservationTime.
Run `npx prisma migrate dev --name init`. Create global PrismaService.

## Done When
- Migration runs cleanly, PrismaService injectable.
