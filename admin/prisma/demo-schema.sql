-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "Role" AS ENUM ('OWNER', 'STAFF', 'ADMIN', 'AGENCY_ADMIN', 'AGENCY_MEMBER', 'PROCESSOR');

-- CreateEnum
CREATE TYPE "PublishStatus" AS ENUM ('DRAFT', 'PUBLISHED', 'ARCHIVED');

-- CreateEnum
CREATE TYPE "PaymentOption" AS ENUM ('BYOD', 'FINANCING', 'PREPAID');

-- CreateEnum
CREATE TYPE "BillingType" AS ENUM ('PREPAID', 'POSTPAID');

-- CreateEnum
CREATE TYPE "InternetTech" AS ENUM ('FIBRE', 'CABLE', 'DSL', 'FIXED_WIRELESS', 'SATELLITE');

-- CreateEnum
CREATE TYPE "InquiryType" AS ENUM ('MOBILE', 'INTERNET', 'GENERAL');

-- CreateEnum
CREATE TYPE "InquiryStatus" AS ENUM ('NEW', 'DISPATCHED', 'PROCESSING', 'SUCCEEDED', 'FAILED', 'RETURNED', 'CANCELLED', 'SPAM');

-- CreateTable
CREATE TABLE "User" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "passwordHash" TEXT NOT NULL,
    "role" "Role" NOT NULL DEFAULT 'STAFF',
    "active" BOOLEAN NOT NULL DEFAULT true,
    "sessionVersion" INTEGER NOT NULL DEFAULT 0,
    "deletedAt" TIMESTAMP(3),
    "failedLoginCount" INTEGER NOT NULL DEFAULT 0,
    "lockedUntil" TIMESTAMP(3),
    "lastLoginAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "totpSecretEnc" TEXT,
    "totpEnabledAt" TIMESTAMP(3),
    "totpLastStep" INTEGER,
    "agencyId" TEXT,

    CONSTRAINT "User_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Agency" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "allCarriers" BOOLEAN NOT NULL DEFAULT true,
    "canSendLinks" BOOLEAN NOT NULL DEFAULT true,
    "canSeeResultNumbers" BOOLEAN NOT NULL DEFAULT true,
    "canUseOurMailer" BOOLEAN NOT NULL DEFAULT false,
    "smtpProvider" TEXT,
    "smtpHost" TEXT,
    "smtpPort" INTEGER,
    "smtpSecure" BOOLEAN NOT NULL DEFAULT false,
    "smtpUser" TEXT,
    "smtpPassEnc" TEXT,
    "smtpFromName" TEXT,
    "smtpFrom" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Agency_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Passkey" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "credentialId" TEXT NOT NULL,
    "publicKey" BYTEA NOT NULL,
    "counter" INTEGER NOT NULL DEFAULT 0,
    "transports" TEXT[],
    "deviceType" TEXT,
    "backedUp" BOOLEAN NOT NULL DEFAULT false,
    "name" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastUsedAt" TIMESTAMP(3),

    CONSTRAINT "Passkey_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SecuritySetting" (
    "id" TEXT NOT NULL DEFAULT 'security',
    "twoFactorEnabled" BOOLEAN NOT NULL DEFAULT false,
    "totpEnabled" BOOLEAN NOT NULL DEFAULT false,
    "passkeyEnabled" BOOLEAN NOT NULL DEFAULT false,
    "requireOwner" BOOLEAN NOT NULL DEFAULT false,
    "requireStaff" BOOLEAN NOT NULL DEFAULT false,
    "requireAgency" BOOLEAN NOT NULL DEFAULT false,
    "requireProcessor" BOOLEAN NOT NULL DEFAULT false,
    "ipLoginLimitEnabled" BOOLEAN NOT NULL DEFAULT false,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "SecuritySetting_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "LoginTicket" (
    "id" TEXT NOT NULL,
    "tokenHash" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "stage" TEXT NOT NULL,
    "challenge" TEXT,
    "ipHash" TEXT,
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "LoginTicket_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "LoginAttempt" (
    "id" TEXT NOT NULL,
    "ipHash" TEXT NOT NULL,
    "success" BOOLEAN NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "LoginAttempt_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Carrier" (
    "id" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "nameZh" TEXT,
    "parentName" TEXT,
    "brandColor" TEXT NOT NULL DEFAULT '#1d1d1f',
    "logoUrl" TEXT,
    "simFee" DECIMAL(8,2),
    "esimFee" DECIMAL(8,2),
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Carrier_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "MobilePlan" (
    "id" TEXT NOT NULL,
    "carrierId" TEXT NOT NULL,
    "titleEn" TEXT NOT NULL,
    "titleZh" TEXT,
    "dataEn" TEXT NOT NULL,
    "dataZh" TEXT,
    "network" TEXT NOT NULL DEFAULT '5G',
    "paymentOption" "PaymentOption" NOT NULL DEFAULT 'BYOD',
    "billing" "BillingType" NOT NULL DEFAULT 'POSTPAID',
    "price" DECIMAL(8,2) NOT NULL,
    "promoPrice" DECIMAL(8,2),
    "simFee" DECIMAL(8,2),
    "esimFee" DECIMAL(8,2),
    "promoMonths" INTEGER,
    "contractMonths" INTEGER,
    "featuresEn" TEXT[],
    "featuresZh" TEXT[],
    "badgeEn" TEXT,
    "badgeZh" TEXT,
    "finePrintEn" TEXT,
    "finePrintZh" TEXT,
    "featured" BOOLEAN NOT NULL DEFAULT false,
    "status" "PublishStatus" NOT NULL DEFAULT 'DRAFT',
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "MobilePlan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "InternetPlan" (
    "id" TEXT NOT NULL,
    "carrierId" TEXT NOT NULL,
    "titleEn" TEXT NOT NULL,
    "titleZh" TEXT,
    "technology" "InternetTech" NOT NULL DEFAULT 'FIBRE',
    "billing" "BillingType" NOT NULL DEFAULT 'POSTPAID',
    "downloadMbps" INTEGER NOT NULL,
    "uploadMbps" INTEGER NOT NULL,
    "dataCapEn" TEXT NOT NULL DEFAULT 'Unlimited',
    "dataCapZh" TEXT,
    "price" DECIMAL(8,2) NOT NULL,
    "promoPrice" DECIMAL(8,2),
    "promoMonths" INTEGER,
    "contractMonths" INTEGER,
    "featuresEn" TEXT[],
    "featuresZh" TEXT[],
    "badgeEn" TEXT,
    "badgeZh" TEXT,
    "finePrintEn" TEXT,
    "finePrintZh" TEXT,
    "featured" BOOLEAN NOT NULL DEFAULT false,
    "status" "PublishStatus" NOT NULL DEFAULT 'DRAFT',
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "InternetPlan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Promotion" (
    "id" TEXT NOT NULL,
    "carrierId" TEXT,
    "titleEn" TEXT NOT NULL,
    "titleZh" TEXT,
    "subtitleEn" TEXT,
    "subtitleZh" TEXT,
    "highlightEn" TEXT,
    "highlightZh" TEXT,
    "highlightNoteEn" TEXT,
    "highlightNoteZh" TEXT,
    "bodyEn" TEXT,
    "bodyZh" TEXT,
    "category" TEXT NOT NULL DEFAULT 'mobile',
    "ctaLabelEn" TEXT,
    "ctaLabelZh" TEXT,
    "theme" TEXT NOT NULL DEFAULT 'light',
    "startsAt" TIMESTAMP(3),
    "endsAt" TIMESTAMP(3),
    "featured" BOOLEAN NOT NULL DEFAULT false,
    "status" "PublishStatus" NOT NULL DEFAULT 'DRAFT',
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Promotion_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Store" (
    "id" TEXT NOT NULL,
    "nameEn" TEXT NOT NULL,
    "nameZh" TEXT,
    "address" TEXT NOT NULL,
    "city" TEXT NOT NULL,
    "province" TEXT NOT NULL DEFAULT 'ON',
    "postalCode" TEXT,
    "phone" TEXT,
    "hoursEn" TEXT,
    "hoursZh" TEXT,
    "mapUrl" TEXT,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Store_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Inquiry" (
    "id" TEXT NOT NULL,
    "reference" TEXT NOT NULL,
    "type" "InquiryType" NOT NULL,
    "planId" TEXT,
    "planTitle" TEXT,
    "carrierName" TEXT,
    "planPrice" DECIMAL(8,2),
    "name" TEXT NOT NULL,
    "firstName" TEXT NOT NULL DEFAULT '',
    "lastName" TEXT NOT NULL DEFAULT '',
    "customerType" TEXT NOT NULL DEFAULT 'PERSONAL',
    "companyName" TEXT,
    "phone" TEXT NOT NULL,
    "email" TEXT,
    "postalCode" TEXT,
    "planBilling" "BillingType",
    "addressLine" TEXT,
    "addressUnit" TEXT,
    "city" TEXT,
    "province" TEXT,
    "birthDate" DATE,
    "idOption" TEXT,
    "idMasked" JSONB,
    "idDataEnc" TEXT,
    "idPurgedAt" TIMESTAMP(3),
    "simFee" DECIMAL(8,2),
    "lineOption" TEXT,
    "simType" TEXT,
    "iccid" TEXT,
    "eid" TEXT,
    "imei" TEXT,
    "portNumber" TEXT,
    "currentCarrier" TEXT,
    "portAccountEnc" TEXT,
    "portAccountLast4" TEXT,
    "closedAt" TIMESTAMP(3),
    "preferredContact" TEXT NOT NULL DEFAULT 'phone',
    "preferredLanguage" TEXT NOT NULL DEFAULT 'en',
    "bestTime" TEXT,
    "message" TEXT,
    "status" "InquiryStatus" NOT NULL DEFAULT 'NEW',
    "assignedToId" TEXT,
    "ipHash" TEXT,
    "userAgent" TEXT,
    "consent" BOOLEAN NOT NULL DEFAULT false,
    "source" TEXT NOT NULL DEFAULT 'WEB',
    "orderInfo" JSONB,
    "termsText" TEXT,
    "termsAcceptedAt" TIMESTAMP(3),
    "agencyId" TEXT,
    "placedById" TEXT,
    "dispatchCarrierId" TEXT,
    "dispatchedAt" TIMESTAMP(3),
    "processorId" TEXT,
    "resultPhone" TEXT,
    "resultAccount" TEXT,
    "resultNote" TEXT,
    "resultAt" TIMESTAMP(3),
    "returnReason" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Inquiry_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "InquiryLink" (
    "id" TEXT NOT NULL,
    "tokenHash" TEXT NOT NULL,
    "tokenEnc" TEXT NOT NULL,
    "type" "InquiryType" NOT NULL,
    "planId" TEXT NOT NULL,
    "locale" TEXT NOT NULL DEFAULT 'zh',
    "name" TEXT,
    "firstName" TEXT,
    "lastName" TEXT,
    "phone" TEXT,
    "email" TEXT,
    "note" TEXT,
    "createdById" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "openedAt" TIMESTAMP(3),
    "usedAt" TIMESTAMP(3),
    "revokedAt" TIMESTAMP(3),
    "emailedTo" TEXT,
    "emailedAt" TIMESTAMP(3),
    "inquiryId" TEXT,
    "agencyId" TEXT,
    "selfEntry" BOOLEAN NOT NULL DEFAULT false,
    "replacesId" TEXT,

    CONSTRAINT "InquiryLink_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "InquiryEvent" (
    "id" TEXT NOT NULL,
    "inquiryId" TEXT NOT NULL,
    "type" TEXT NOT NULL,
    "actorId" TEXT,
    "detail" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "InquiryEvent_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "InquiryNote" (
    "id" TEXT NOT NULL,
    "inquiryId" TEXT NOT NULL,
    "authorId" TEXT,
    "body" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "InquiryNote_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SiteSetting" (
    "id" TEXT NOT NULL DEFAULT 'site',
    "storeNameEn" TEXT NOT NULL DEFAULT 'TelSell Demo',
    "storeNameZh" TEXT NOT NULL DEFAULT 'TelSell Demo',
    "taglineEn" TEXT NOT NULL DEFAULT 'Authorized dealer for Canada''s major carriers.',
    "taglineZh" TEXT NOT NULL DEFAULT '加拿大主要运营商授权经销商',
    "phone" TEXT,
    "email" TEXT,
    "disclaimerEn" TEXT,
    "disclaimerZh" TEXT,
    "linkTermsEn" TEXT,
    "linkTermsZh" TEXT,
    "homeCopy" JSONB,
    "smtpProvider" TEXT,
    "smtpHost" TEXT,
    "smtpPort" INTEGER,
    "smtpSecure" BOOLEAN NOT NULL DEFAULT false,
    "smtpUser" TEXT,
    "smtpPassEnc" TEXT,
    "smtpFromName" TEXT,
    "smtpFrom" TEXT,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "SiteSetting_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AuditLog" (
    "id" TEXT NOT NULL,
    "userId" TEXT,
    "action" TEXT NOT NULL,
    "entity" TEXT NOT NULL,
    "entityId" TEXT,
    "detail" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "AuditLog_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "_AgencyCarriers" (
    "A" TEXT NOT NULL,
    "B" TEXT NOT NULL,

    CONSTRAINT "_AgencyCarriers_AB_pkey" PRIMARY KEY ("A","B")
);

-- CreateTable
CREATE TABLE "_ProcessorCarriers" (
    "A" TEXT NOT NULL,
    "B" TEXT NOT NULL,

    CONSTRAINT "_ProcessorCarriers_AB_pkey" PRIMARY KEY ("A","B")
);

-- CreateTable
CREATE TABLE "_PromotionMobilePlans" (
    "A" TEXT NOT NULL,
    "B" TEXT NOT NULL,

    CONSTRAINT "_PromotionMobilePlans_AB_pkey" PRIMARY KEY ("A","B")
);

-- CreateTable
CREATE TABLE "_PromotionInternetPlans" (
    "A" TEXT NOT NULL,
    "B" TEXT NOT NULL,

    CONSTRAINT "_PromotionInternetPlans_AB_pkey" PRIMARY KEY ("A","B")
);

-- CreateIndex
CREATE UNIQUE INDEX "User_email_key" ON "User"("email");

-- CreateIndex
CREATE INDEX "User_agencyId_idx" ON "User"("agencyId");

-- CreateIndex
CREATE UNIQUE INDEX "Passkey_credentialId_key" ON "Passkey"("credentialId");

-- CreateIndex
CREATE INDEX "Passkey_userId_idx" ON "Passkey"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "LoginTicket_tokenHash_key" ON "LoginTicket"("tokenHash");

-- CreateIndex
CREATE INDEX "LoginTicket_expiresAt_idx" ON "LoginTicket"("expiresAt");

-- CreateIndex
CREATE INDEX "LoginAttempt_ipHash_createdAt_idx" ON "LoginAttempt"("ipHash", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "Carrier_slug_key" ON "Carrier"("slug");

-- CreateIndex
CREATE INDEX "MobilePlan_status_featured_idx" ON "MobilePlan"("status", "featured");

-- CreateIndex
CREATE INDEX "MobilePlan_carrierId_idx" ON "MobilePlan"("carrierId");

-- CreateIndex
CREATE INDEX "InternetPlan_status_featured_idx" ON "InternetPlan"("status", "featured");

-- CreateIndex
CREATE INDEX "InternetPlan_carrierId_idx" ON "InternetPlan"("carrierId");

-- CreateIndex
CREATE INDEX "Promotion_status_featured_idx" ON "Promotion"("status", "featured");

-- CreateIndex
CREATE UNIQUE INDEX "Inquiry_reference_key" ON "Inquiry"("reference");

-- CreateIndex
CREATE INDEX "Inquiry_agencyId_createdAt_idx" ON "Inquiry"("agencyId", "createdAt");

-- CreateIndex
CREATE INDEX "Inquiry_dispatchCarrierId_status_idx" ON "Inquiry"("dispatchCarrierId", "status");

-- CreateIndex
CREATE INDEX "Inquiry_status_createdAt_idx" ON "Inquiry"("status", "createdAt");

-- CreateIndex
CREATE INDEX "Inquiry_ipHash_createdAt_idx" ON "Inquiry"("ipHash", "createdAt");

-- CreateIndex
CREATE INDEX "Inquiry_closedAt_idx" ON "Inquiry"("closedAt");

-- CreateIndex
CREATE UNIQUE INDEX "InquiryLink_tokenHash_key" ON "InquiryLink"("tokenHash");

-- CreateIndex
CREATE INDEX "InquiryLink_createdAt_idx" ON "InquiryLink"("createdAt");

-- CreateIndex
CREATE INDEX "InquiryLink_agencyId_createdAt_idx" ON "InquiryLink"("agencyId", "createdAt");

-- CreateIndex
CREATE INDEX "InquiryLink_inquiryId_idx" ON "InquiryLink"("inquiryId");

-- CreateIndex
CREATE INDEX "InquiryEvent_inquiryId_createdAt_idx" ON "InquiryEvent"("inquiryId", "createdAt");

-- CreateIndex
CREATE INDEX "AuditLog_entity_createdAt_idx" ON "AuditLog"("entity", "createdAt");

-- CreateIndex
CREATE INDEX "_AgencyCarriers_B_index" ON "_AgencyCarriers"("B");

-- CreateIndex
CREATE INDEX "_ProcessorCarriers_B_index" ON "_ProcessorCarriers"("B");

-- CreateIndex
CREATE INDEX "_PromotionMobilePlans_B_index" ON "_PromotionMobilePlans"("B");

-- CreateIndex
CREATE INDEX "_PromotionInternetPlans_B_index" ON "_PromotionInternetPlans"("B");

-- AddForeignKey
ALTER TABLE "User" ADD CONSTRAINT "User_agencyId_fkey" FOREIGN KEY ("agencyId") REFERENCES "Agency"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Passkey" ADD CONSTRAINT "Passkey_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "MobilePlan" ADD CONSTRAINT "MobilePlan_carrierId_fkey" FOREIGN KEY ("carrierId") REFERENCES "Carrier"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "InternetPlan" ADD CONSTRAINT "InternetPlan_carrierId_fkey" FOREIGN KEY ("carrierId") REFERENCES "Carrier"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Promotion" ADD CONSTRAINT "Promotion_carrierId_fkey" FOREIGN KEY ("carrierId") REFERENCES "Carrier"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Inquiry" ADD CONSTRAINT "Inquiry_agencyId_fkey" FOREIGN KEY ("agencyId") REFERENCES "Agency"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Inquiry" ADD CONSTRAINT "Inquiry_placedById_fkey" FOREIGN KEY ("placedById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Inquiry" ADD CONSTRAINT "Inquiry_dispatchCarrierId_fkey" FOREIGN KEY ("dispatchCarrierId") REFERENCES "Carrier"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Inquiry" ADD CONSTRAINT "Inquiry_processorId_fkey" FOREIGN KEY ("processorId") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "InquiryLink" ADD CONSTRAINT "InquiryLink_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "InquiryLink" ADD CONSTRAINT "InquiryLink_inquiryId_fkey" FOREIGN KEY ("inquiryId") REFERENCES "Inquiry"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "InquiryLink" ADD CONSTRAINT "InquiryLink_agencyId_fkey" FOREIGN KEY ("agencyId") REFERENCES "Agency"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "InquiryEvent" ADD CONSTRAINT "InquiryEvent_inquiryId_fkey" FOREIGN KEY ("inquiryId") REFERENCES "Inquiry"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "InquiryEvent" ADD CONSTRAINT "InquiryEvent_actorId_fkey" FOREIGN KEY ("actorId") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "InquiryNote" ADD CONSTRAINT "InquiryNote_inquiryId_fkey" FOREIGN KEY ("inquiryId") REFERENCES "Inquiry"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "InquiryNote" ADD CONSTRAINT "InquiryNote_authorId_fkey" FOREIGN KEY ("authorId") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AuditLog" ADD CONSTRAINT "AuditLog_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "_AgencyCarriers" ADD CONSTRAINT "_AgencyCarriers_A_fkey" FOREIGN KEY ("A") REFERENCES "Agency"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "_AgencyCarriers" ADD CONSTRAINT "_AgencyCarriers_B_fkey" FOREIGN KEY ("B") REFERENCES "Carrier"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "_ProcessorCarriers" ADD CONSTRAINT "_ProcessorCarriers_A_fkey" FOREIGN KEY ("A") REFERENCES "Carrier"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "_ProcessorCarriers" ADD CONSTRAINT "_ProcessorCarriers_B_fkey" FOREIGN KEY ("B") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "_PromotionMobilePlans" ADD CONSTRAINT "_PromotionMobilePlans_A_fkey" FOREIGN KEY ("A") REFERENCES "MobilePlan"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "_PromotionMobilePlans" ADD CONSTRAINT "_PromotionMobilePlans_B_fkey" FOREIGN KEY ("B") REFERENCES "Promotion"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "_PromotionInternetPlans" ADD CONSTRAINT "_PromotionInternetPlans_A_fkey" FOREIGN KEY ("A") REFERENCES "InternetPlan"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "_PromotionInternetPlans" ADD CONSTRAINT "_PromotionInternetPlans_B_fkey" FOREIGN KEY ("B") REFERENCES "Promotion"("id") ON DELETE CASCADE ON UPDATE CASCADE;

