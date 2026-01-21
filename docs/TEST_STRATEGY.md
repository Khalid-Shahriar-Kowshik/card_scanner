# Business Card Scanner - Comprehensive Test Strategy

**Version:** 1.0.0  
**Date:** January 21, 2026  
**Author:** QA Engineering Team  
**Status:** Production-Ready Testing

---

## Table of Contents

1. [Test Plan Overview](#1-test-plan-overview)
2. [Functional Test Cases](#2-functional-test-cases)
3. [Multilingual Testing](#3-multilingual-testing)
4. [Local Storage & Data Integrity Tests](#4-local-storage--data-integrity-tests)
5. [Notes UI & CRUD Tests](#5-notes-ui--crud-tests)
6. [Performance Testing](#6-performance-testing)
7. [Offline & Error Handling Tests](#7-offline--error-handling-tests)
8. [Security & Privacy Tests](#8-security--privacy-tests)
9. [Automation Strategy](#9-automation-strategy)
10. [Bug Reporting Format](#10-bug-reporting-format)
11. [Risk Analysis](#11-risk-analysis)
12. [Release Readiness Checklist](#12-release-readiness-checklist)

---

## 1. Test Plan Overview

### 1.1 Test Scope

#### In-Scope

| Category | Components |
|----------|------------|
| **Camera Module** | Front/back capture, retake, orientation, preview, flash control |
| **OCR Engine** | Text recognition (Latin, Bengali, Devanagari scripts), language detection |
| **Field Classifier** | Name, phone, email, company, job title, website, address, social media extraction |
| **Data Layer** | Drift SQLite database, image file storage, CRUD operations |
| **UI/UX** | Material 3 theme, animations, responsive layouts, accessibility |
| **State Management** | Riverpod providers, state persistence, error states |
| **Offline Functionality** | Full offline operation, data persistence, no network dependency |

#### Out-of-Scope

| Category | Reason |
|----------|--------|
| Cloud sync | No cloud integration in v1.0 |
| AR overlay scanning | Feature not implemented |
| Batch scanning | Single card flow only |
| Export to contacts | Future enhancement |
| Multi-user support | Single-user app |

### 1.2 Test Environments

```
┌─────────────────────────────────────────────────────────────────────┐
│                        TEST ENVIRONMENT MATRIX                       │
├─────────────────────────────────────────────────────────────────────┤
│  TIER 1 - PRIMARY (Must Pass)                                       │
│  ├── Android 14 (API 34) - Physical Device (Pixel 7)               │
│  ├── Android 12 (API 31) - Physical Device (Samsung Galaxy A52)    │
│  ├── iOS 17.x - Physical Device (iPhone 14)                        │
│  └── iOS 16.x - Physical Device (iPhone 12)                        │
├─────────────────────────────────────────────────────────────────────┤
│  TIER 2 - SECONDARY (Should Pass)                                   │
│  ├── Android 11 (API 30) - Emulator                                │
│  ├── Android 10 (API 29) - Low-end device (Redmi 9A)               │
│  └── iOS 15.x - Simulator                                          │
├─────────────────────────────────────────────────────────────────────┤
│  TIER 3 - EXPLORATORY                                               │
│  ├── Tablets (iPad Air, Samsung Tab S7)                            │
│  ├── Foldables (Samsung Z Fold)                                    │
│  └── Android Go devices                                             │
└─────────────────────────────────────────────────────────────────────┘
```

### 1.3 Risks & Mitigation

| Risk ID | Risk Description | Probability | Impact | Mitigation Strategy |
|---------|-----------------|-------------|--------|---------------------|
| R001 | OCR fails on stylized fonts | High | Medium | Implement confidence thresholds; allow manual correction |
| R002 | Bengali/Hindi script recognition degraded | Medium | High | Dual-script recognizer; extensive script-specific test data |
| R003 | Camera crashes on low-memory devices | Medium | High | Memory monitoring; graceful degradation; image compression |
| R004 | Database corruption on unexpected termination | Low | Critical | WAL mode; transaction safety; backup mechanism |
| R005 | Image storage fills device space | Low | Medium | Image compression; storage quota warnings |
| R006 | Field misclassification (phone as name) | High | Medium | Confidence scoring; user review step |
| R007 | App state loss on configuration change | Medium | Medium | SavedStateHandle; proper lifecycle handling |

---

## 2. Functional Test Cases

### 2.1 Camera & Image Capture

#### TC-CAM-001: Front Card Capture Flow

| Field | Value |
|-------|-------|
| **Priority** | P0 - Critical |
| **Preconditions** | Camera permission granted, app on home screen |
| **Test Data** | Physical business card with clear text |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Tap "Scan" FAB | Camera screen opens with card overlay guide |
| 2 | Position card within frame | Card frame indicator shows green when aligned |
| 3 | Hold steady for 1 second | Auto-capture triggers OR capture button enabled |
| 4 | Tap capture button | Shutter animation plays; preview shows captured image |
| 5 | Verify preview image | Image clearly shows card front; cropped to card bounds |

#### TC-CAM-002: Back Card Capture (Optional)

| Field | Value |
|-------|-------|
| **Priority** | P0 - Critical |
| **Preconditions** | Front card captured successfully |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | On preview screen, tap "Add Back" | Camera reopens with "Back Side" indicator |
| 2 | Capture back image | Preview shows both front and back thumbnails |
| 3 | Tap "Skip Back" instead | Proceeds with front-only card |

#### TC-CAM-003: Retake Functionality

| Field | Value |
|-------|-------|
| **Priority** | P1 - High |
| **Preconditions** | Image captured (front or back) |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Tap "Retake" on preview | Camera reopens; previous capture discarded |
| 2 | Capture new image | New image replaces previous |
| 3 | Verify no orphan files | Old image file deleted from storage |

#### TC-CAM-004: Orientation Changes During Capture

| Field | Value |
|-------|-------|
| **Priority** | P1 - High |
| **Edge Case** | Yes |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Open camera in portrait | Camera preview in portrait |
| 2 | Rotate device to landscape | Preview smoothly rotates; overlay adjusts |
| 3 | Capture in landscape | Image saved with correct orientation metadata |
| 4 | Rotate back to portrait | UI adjusts; captured image displays correctly |

#### TC-CAM-005: Poor Lighting Conditions

| Field | Value |
|-------|-------|
| **Priority** | P1 - High |
| **Environment** | Dim room (<50 lux) |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Open camera in low light | Low light warning displayed |
| 2 | Flash toggle visible | Flash icon appears in UI |
| 3 | Enable flash | Flash activates; preview brightens |
| 4 | Capture image | Image properly exposed with flash |

#### TC-CAM-006: Blurred Image Detection

| Field | Value |
|-------|-------|
| **Priority** | P2 - Medium |
| **Edge Case** | Yes |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Intentionally move device during capture | Blurred image captured |
| 2 | System analyzes blur | Warning: "Image may be blurry. Retake?" |
| 3 | Proceed anyway | OCR attempts processing; likely low confidence |
| 4 | Retake | Camera reopens for better capture |

#### TC-CAM-007: Partial Card Visibility

| Field | Value |
|-------|-------|
| **Priority** | P2 - Medium |
| **Edge Case** | Yes |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Position card partially outside frame | Frame indicator shows yellow/warning |
| 2 | Capture anyway | Image captured; OCR processes visible portion |
| 3 | Review extracted fields | Only visible fields extracted; others marked unknown |

#### TC-CAM-008: Gallery Import

| Field | Value |
|-------|-------|
| **Priority** | P1 - High |
| **Preconditions** | Business card image in device gallery |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | On camera screen, tap gallery icon | System image picker opens |
| 2 | Select business card image | Image loaded into preview |
| 3 | Proceed with processing | OCR processes gallery image same as captured |

---

### 2.2 OCR Engine Test Cases

#### TC-OCR-001: Clear Printed English Text

| Field | Value |
|-------|-------|
| **Priority** | P0 - Critical |
| **Test Data** | Standard business card, Arial/Helvetica font, 10-12pt |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Capture clear business card | Image captured successfully |
| 2 | Wait for OCR processing | Processing indicator shows progress |
| 3 | Review extracted text | 95%+ of text correctly extracted |
| 4 | Check special characters | @, +, -, (), correctly recognized |
| 5 | Verify phone numbers | All digits accurate; formatting preserved |

#### TC-OCR-002: Stylized/Decorative Fonts

| Field | Value |
|-------|-------|
| **Priority** | P1 - High |
| **Test Data** | Card with script font, decorative company name |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Capture card with stylized fonts | Processing completes |
| 2 | Review extraction | Main text extracted; stylized portions may have lower confidence |
| 3 | Verify confidence indicators | Low-confidence fields marked for review |
| 4 | Manual correction available | User can edit misrecognized text |

#### TC-OCR-003: Logo Adjacent to Text

| Field | Value |
|-------|-------|
| **Priority** | P2 - Medium |
| **Test Data** | Card with logo next to company name |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Capture card with logo | Processing completes |
| 2 | Review extraction | Text near logo correctly extracted |
| 3 | Logo not interpreted as text | No garbage characters from logo area |

#### TC-OCR-004: Mixed Language Card (English + Bangla)

| Field | Value |
|-------|-------|
| **Priority** | P0 - Critical |
| **Test Data** | Card with English name, Bengali company name |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Capture mixed-language card | Processing shows language detection |
| 2 | English text extracted | All English text accurate |
| 3 | Bengali text extracted | Bengali script recognized correctly |
| 4 | Languages tagged | Card marked as "English + বাংলা" |
| 5 | Unicode preserved | Bengali characters stored/displayed correctly |

#### TC-OCR-005: Handwritten Text Handling

| Field | Value |
|-------|-------|
| **Priority** | P2 - Medium |
| **Test Data** | Card with handwritten notes |
| **Expected Behavior** | Graceful degradation |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Capture card with handwriting | Processing completes |
| 2 | Review extraction | Printed text extracted; handwriting ignored or low-confidence |
| 3 | No crash or hang | System handles gracefully |
| 4 | User can manually add | Manual field entry available |

#### TC-OCR-006: QR Code on Card

| Field | Value |
|-------|-------|
| **Priority** | P3 - Low |
| **Test Data** | Card with QR code (vCard or URL) |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Capture card with QR | Processing completes |
| 2 | QR not decoded | QR code ignored (feature not in scope) |
| 3 | Text around QR extracted | Surrounding text correctly extracted |

#### TC-OCR-007: Very Small Text

| Field | Value |
|-------|-------|
| **Priority** | P2 - Medium |
| **Test Data** | Card with 6pt legal text |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Capture card with small text | Processing completes |
| 2 | Small text recognition | Best effort extraction; may have lower accuracy |
| 3 | Primary info extracted | Name, phone, email (larger text) prioritized |

#### TC-OCR-008: Vertical Text Layout

| Field | Value |
|-------|-------|
| **Priority** | P2 - Medium |
| **Test Data** | Japanese-style vertical text card |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Capture vertical text card | Processing completes |
| 2 | Text extraction | Vertical text recognized (best effort) |
| 3 | No crash | System handles unusual layouts |

---

### 2.3 Field Classification Test Cases

#### TC-CLASS-001: Name Detection

| Field | Value |
|-------|-------|
| **Priority** | P0 - Critical |
| **Test Data** | Various name formats |

| Scenario | Input | Expected Classification |
|----------|-------|------------------------|
| Simple name | "John Smith" | Name (High Confidence) |
| Name with title | "Dr. Sarah Johnson" | Name (High Confidence) |
| Name with suffix | "James Wilson III" | Name (High Confidence) |
| Bengali name | "রাহুল শর্মা" | Name (High Confidence) |
| Hindi name | "राहुल शर्मा" | Name (High Confidence) |
| All caps name | "MICHAEL BROWN" | Name (Medium Confidence) |
| Name near "CEO" | "CEO John Doe" | Name: "John Doe", Title: "CEO" |

#### TC-CLASS-002: Phone Number Detection

| Field | Value |
|-------|-------|
| **Priority** | P0 - Critical |

| Scenario | Input | Expected Classification |
|----------|-------|------------------------|
| US format | "(555) 123-4567" | Phone (High Confidence) |
| International | "+1 555 123 4567" | Phone (High Confidence) |
| Bangladesh | "+880 1712-345678" | Phone (High Confidence) |
| India | "+91 98765 43210" | Phone (High Confidence) |
| Multiple phones | "Tel: 555-1234\nFax: 555-5678" | 2 Phone fields |
| With label | "Mobile: 555-1234" | Phone with "Mobile" metadata |
| Without label | "555-123-4567" | Phone (Medium Confidence) |

#### TC-CLASS-003: Email Detection

| Field | Value |
|-------|-------|
| **Priority** | P0 - Critical |

| Scenario | Input | Expected Classification |
|----------|-------|------------------------|
| Standard | "john@company.com" | Email (High Confidence) |
| With subdomain | "john@mail.company.co.uk" | Email (High Confidence) |
| Plus addressing | "john+work@gmail.com" | Email (High Confidence) |
| Unicode domain | "user@例え.jp" | Email (Medium Confidence) |
| Multiple emails | Two email addresses | 2 Email fields |
| False positive | "sales@2x" | NOT classified as email |

#### TC-CLASS-004: Company Name Detection

| Field | Value |
|-------|-------|
| **Priority** | P1 - High |

| Scenario | Input | Expected Classification |
|----------|-------|------------------------|
| With suffix | "Acme Corporation" | Company (High Confidence) |
| Inc/LLC | "TechStart Inc." | Company (High Confidence) |
| Bengali company | "বাংলাদেশ ব্যাংক" | Company (High Confidence) |
| Without suffix | "Google" | Company (Medium Confidence) |
| Near logo position | Text at top of card | Company (position heuristic) |

#### TC-CLASS-005: Job Title Detection

| Field | Value |
|-------|-------|
| **Priority** | P1 - High |

| Scenario | Input | Expected Classification |
|----------|-------|------------------------|
| Standard title | "Software Engineer" | Job Title (High Confidence) |
| Executive | "Chief Executive Officer" | Job Title (High Confidence) |
| Abbreviated | "Sr. VP of Sales" | Job Title (High Confidence) |
| Bengali title | "ব্যবস্থাপনা পরিচালক" | Job Title (High Confidence) |
| Department included | "Manager, IT Department" | Job Title |

#### TC-CLASS-006: Website Detection

| Field | Value |
|-------|-------|
| **Priority** | P1 - High |

| Scenario | Input | Expected Classification |
|----------|-------|------------------------|
| Full URL | "https://www.company.com" | Website (High Confidence) |
| Without protocol | "www.company.com" | Website (High Confidence) |
| Domain only | "company.com" | Website (Medium Confidence) |
| With path | "company.com/about" | Website (High Confidence) |
| LinkedIn | "linkedin.com/in/johndoe" | Social (LinkedIn) |

#### TC-CLASS-007: Address Detection

| Field | Value |
|-------|-------|
| **Priority** | P1 - High |

| Scenario | Input | Expected Classification |
|----------|-------|------------------------|
| US address | "123 Main St, City, ST 12345" | Address (High Confidence) |
| Multi-line | "123 Main Street\nSuite 456\nCity, ST 12345" | Address (merged) |
| Bangladesh | "House 42, Road 11, Banani, Dhaka 1213" | Address (High Confidence) |
| India | "123, MG Road, Bangalore 560001" | Address (High Confidence) |
| PO Box | "P.O. Box 1234" | Address (High Confidence) |

#### TC-CLASS-008: Social Media Detection

| Field | Value |
|-------|-------|
| **Priority** | P2 - Medium |

| Scenario | Input | Expected Classification |
|----------|-------|------------------------|
| Twitter handle | "@johndoe" | Social (Twitter) |
| LinkedIn URL | "linkedin.com/in/johndoe" | Social (LinkedIn) |
| Facebook | "facebook.com/johndoe" | Social (Facebook) |
| Instagram | "@johndoe (Instagram icon nearby)" | Social (Instagram) |

#### TC-CLASS-009: Unknown Field Handling

| Field | Value |
|-------|-------|
| **Priority** | P2 - Medium |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | OCR extracts unrecognized text | Field marked as "Unknown" |
| 2 | Confidence below threshold | Field shown in review screen |
| 3 | User can reclassify | Dropdown allows type selection |
| 4 | Reclassification persists | Saved with user-selected type |

#### TC-CLASS-010: Manual Correction Persistence

| Field | Value |
|-------|-------|
| **Priority** | P0 - Critical |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Field incorrectly classified | User sees wrong type |
| 2 | User edits field type | Type selector shown |
| 3 | Select correct type | Field updates immediately |
| 4 | Save card | Card saved with correction |
| 5 | Reopen card | Correction persisted |
| 6 | Confidence marked | Field shows "Manually Edited" indicator |

---

## 3. Multilingual Testing

### 3.1 Language-Specific Test Cards

#### TC-LANG-001: English-Only Card

| Field | Value |
|-------|-------|
| **Priority** | P0 - Critical |
| **Test Data** | Standard US business card |

```
┌────────────────────────────────────────┐
│           ACME CORPORATION             │
│                                        │
│         John Smith                     │
│         Senior Engineer                │
│                                        │
│  📧 john.smith@acme.com               │
│  📞 +1 (555) 123-4567                 │
│  🌐 www.acme.com                       │
│                                        │
│  123 Tech Drive, Suite 100             │
│  San Francisco, CA 94105               │
└────────────────────────────────────────┘
```

| Validation | Expected |
|------------|----------|
| Language detected | English |
| All fields extracted | Yes |
| Confidence | >90% overall |

#### TC-LANG-002: Bangla-Only Card

| Field | Value |
|-------|-------|
| **Priority** | P0 - Critical |
| **Test Data** | Bengali business card |

```
┌────────────────────────────────────────┐
│         বাংলাদেশ সফটওয়্যার              │
│                                        │
│         রাহুল আহমেদ                     │
│         প্রধান প্রকৌশলী                   │
│                                        │
│  📧 rahul@bdsoft.com.bd               │
│  📞 +৮৮০ ১৭১২-৩৪৫৬৭৮                  │
│                                        │
│  বাড়ি ৪২, রোড ১১, বনানী                │
│  ঢাকা ১২১৩                             │
└────────────────────────────────────────┘
```

| Validation | Expected |
|------------|----------|
| Language detected | বাংলা (Bengali) |
| Bengali script recognized | Yes |
| Unicode storage | Correct |
| UI rendering | No missing glyphs |
| Bengali digits (০-৯) | Recognized and stored |

#### TC-LANG-003: Hindi-Only Card

| Field | Value |
|-------|-------|
| **Priority** | P0 - Critical |
| **Test Data** | Hindi business card |

```
┌────────────────────────────────────────┐
│          भारत टेक प्राइवेट लिमिटेड        │
│                                        │
│          राहुल शर्मा                     │
│          वरिष्ठ अभियंता                   │
│                                        │
│  📧 rahul@bharattech.co.in            │
│  📞 +91 98765 43210                   │
│                                        │
│  123, एमजी रोड                         │
│  बेंगलुरु 560001                        │
└────────────────────────────────────────┘
```

| Validation | Expected |
|------------|----------|
| Language detected | हिंदी (Hindi) |
| Devanagari script recognized | Yes |
| Mixed Hindi-English | Both extracted |
| Proper conjuncts (संयुक्त अक्षर) | Correctly rendered |

#### TC-LANG-004: Mixed English + Bangla Card

| Field | Value |
|-------|-------|
| **Priority** | P0 - Critical |
| **Test Data** | Bilingual Bangladesh business card |

```
┌────────────────────────────────────────┐
│     BANGLADESH BANK                    │
│     বাংলাদেশ ব্যাংক                      │
│                                        │
│     Md. Rahman                         │
│     Deputy Governor | উপ-গভর্নর         │
│                                        │
│  📧 rahman@bb.org.bd                  │
│  📞 +880 2-9530001                    │
│                                        │
│  Motijheel, Dhaka | মতিঝিল, ঢাকা       │
└────────────────────────────────────────┘
```

| Validation | Expected |
|------------|----------|
| Languages detected | English + বাংলা |
| Both scripts extracted | Yes |
| Field-level language tagging | Correct |
| Same-line mixed script | Both recognized |

#### TC-LANG-005: Mixed English + Hindi Card

| Field | Value |
|-------|-------|
| **Priority** | P0 - Critical |
| **Test Data** | Bilingual India business card |

```
┌────────────────────────────────────────┐
│     STATE BANK OF INDIA                │
│     भारतीय स्टेट बैंक                    │
│                                        │
│     Priya Sharma | प्रिया शर्मा          │
│     Branch Manager                     │
│                                        │
│  📧 priya.sharma@sbi.co.in            │
│  📞 +91 11-23456789                   │
│                                        │
│  Connaught Place | कनॉट प्लेस          │
│  New Delhi 110001                      │
└────────────────────────────────────────┘
```

| Validation | Expected |
|------------|----------|
| Languages detected | English + हिंदी |
| Script switching handled | Yes |
| Name in both scripts | Both captured |

### 3.2 Unicode Storage Verification

#### TC-UNICODE-001: Bengali Unicode Range

| Test | Characters | Unicode Range | Expected |
|------|------------|---------------|----------|
| Bengali letters | অ-ঔ, ক-হ | U+0985-U+09B9 | Stored correctly |
| Bengali vowel signs | া-ৌ | U+09BE-U+09CC | Rendered correctly |
| Bengali digits | ০-৯ | U+09E6-U+09EF | Recognized as digits |
| Bengali punctuation | ৷, ॥ | U+09F7, U+0965 | Preserved |

#### TC-UNICODE-002: Devanagari Unicode Range

| Test | Characters | Unicode Range | Expected |
|------|------------|---------------|----------|
| Devanagari letters | अ-औ, क-ह | U+0905-U+0939 | Stored correctly |
| Devanagari vowel signs | ा-ौ | U+093E-U+094C | Rendered correctly |
| Devanagari digits | ०-९ | U+0966-U+096F | Recognized |
| Nukta | ़ | U+093C | Preserved (क़, ख़, etc.) |

---

## 4. Local Storage & Data Integrity Tests

### 4.1 CRUD Operations

#### TC-STORE-001: Create (Save New Card)

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Complete scan and review | All fields populated |
| 2 | Tap "Save" | Progress indicator shown |
| 3 | Save completes | Toast: "Card saved" |
| 4 | Navigate to home | New card appears in list |
| 5 | Verify database | Card record exists with UUID |
| 6 | Verify image files | Front image saved to app storage |

#### TC-STORE-002: Read (Load Existing Card)

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | From home, tap card | Detail screen opens |
| 2 | All fields displayed | Matches saved data |
| 3 | Images load | Front/back images displayed |
| 4 | Confidence indicators | Shown per field |
| 5 | Multiple rapid opens | No data inconsistency |

#### TC-STORE-003: Update (Edit Card)

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Open card detail | Card displayed |
| 2 | Tap "Edit" | Edit mode enabled |
| 3 | Modify name field | Field updates |
| 4 | Change field type | Type dropdown works |
| 5 | Add new field | Field added to list |
| 6 | Delete a field | Field removed |
| 7 | Tap "Save" | Changes persisted |
| 8 | Reopen card | All changes preserved |
| 9 | Check `updatedAt` | Timestamp updated |

#### TC-STORE-004: Delete Card

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Open card detail | Card displayed |
| 2 | Tap delete icon | Confirmation dialog appears |
| 3 | Tap "Cancel" | Dialog closes; card retained |
| 4 | Tap delete again, confirm | Card deleted |
| 5 | Return to home | Card no longer in list |
| 6 | Verify database | Record removed |
| 7 | Verify images | Image files deleted |

### 4.2 Persistence Tests

#### TC-PERSIST-001: App Restart Persistence

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Save 3 cards | All saved successfully |
| 2 | Force-stop app | App process killed |
| 3 | Relaunch app | Home screen loads |
| 4 | Verify all 3 cards | Present with all data |
| 5 | Open each card | Images and fields intact |

#### TC-PERSIST-002: Device Restart Persistence

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Save cards with various data | Saved successfully |
| 2 | Restart device | Device reboots |
| 3 | Open app | All data persisted |
| 4 | Verify multilingual data | Unicode characters intact |

### 4.3 Scale Testing

#### TC-SCALE-001: Large Card Count (1000+ Cards)

| Field | Value |
|-------|-------|
| **Priority** | P1 - High |
| **Setup** | Programmatically insert 1000+ cards |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Launch app with 1000 cards | App loads within 3 seconds |
| 2 | Scroll through list | Smooth scrolling (60fps) |
| 3 | Search/filter (if implemented) | Results within 500ms |
| 4 | Open card #500 | Loads within 1 second |
| 5 | Memory usage | Below 200MB |
| 6 | Add new card | Completes normally |
| 7 | Delete card | Completes normally |

#### TC-SCALE-002: Large Image Handling

| Field | Value |
|-------|-------|
| **Priority** | P2 - Medium |
| **Test Data** | 4000x3000 pixel image |

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Import large image from gallery | Image loaded |
| 2 | OCR processing | Completes (may take longer) |
| 3 | Image storage | Compressed/resized appropriately |
| 4 | Display in detail | Loads without OOM crash |

### 4.4 Data Integrity Edge Cases

#### TC-INTEGRITY-001: Corrupted Image File

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Save a card normally | Card saved |
| 2 | Manually corrupt image file | File partially deleted |
| 3 | Open card | Placeholder shown; "Image unavailable" |
| 4 | Edit card | Edit works; can add new image |
| 5 | App doesn't crash | Graceful handling |

#### TC-INTEGRITY-002: Database Under Stress

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Rapidly create 10 cards | All saved |
| 2 | Rapidly delete 5 cards | All deleted |
| 3 | Rapid create + delete interleaved | No deadlock; all operations complete |
| 4 | Verify final state | Correct 5 cards remain |

#### TC-INTEGRITY-003: Mid-Save Termination

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Start saving a card | Save in progress |
| 2 | Force-kill app mid-save | App terminates |
| 3 | Relaunch app | App opens normally |
| 4 | Verify database | Either fully saved or not at all (atomic) |
| 5 | No orphan files | Image files cleaned up if save failed |

---

## 5. Notes UI & CRUD Tests

### 5.1 List View Tests

#### TC-UI-001: Empty State

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Fresh install, open app | Empty state illustration shown |
| 2 | Message displayed | "No cards yet. Tap + to scan your first card" |
| 3 | Scan FAB visible | Prominent FAB for scanning |

#### TC-UI-002: Card List Display

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | With cards saved, open app | List of cards shown |
| 2 | Each card shows | Name, company, thumbnail |
| 3 | Tap card | Opens detail view |
| 4 | Long-press card | Context menu (delete, share) |

#### TC-UI-003: Sorting by Date

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Default sort | Newest first |
| 2 | Tap sort toggle | Oldest first |
| 3 | Toggle again | Newest first |
| 4 | New card added | Appears at top (newest) |

### 5.2 Detail View Tests

#### TC-UI-004: Field Display

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Open card detail | All fields shown |
| 2 | Phone fields | Tap to call action visible |
| 3 | Email fields | Tap to email action visible |
| 4 | Website fields | Tap to open browser action |
| 5 | Address fields | Tap to open maps action |

#### TC-UI-005: Image Gallery

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Card with front + back | Both images accessible |
| 2 | Swipe/tap to switch | Smooth transition |
| 3 | Tap image | Full-screen viewer opens |
| 4 | Pinch to zoom | Zoom works smoothly |

### 5.3 Edit Flow Tests

#### TC-UI-006: Edit Mode Entry/Exit

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Tap edit button | Edit mode enabled |
| 2 | Fields become editable | Text fields enabled |
| 3 | Cancel editing | Confirmation if changes made |
| 4 | Discard changes | Returns to view mode; no changes saved |
| 5 | Save changes | Returns to view mode; changes saved |

#### TC-UI-007: Add Field Manually

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | In edit mode, tap "Add Field" | Field type selector shown |
| 2 | Select "Phone" | New phone field added |
| 3 | Enter value | Value accepted |
| 4 | Save | New field persisted |

#### TC-UI-008: Delete Field

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | In edit mode, swipe field left | Delete option appears |
| 2 | Tap delete | Field removed from UI |
| 3 | Save | Field deletion persisted |
| 4 | Cancel instead | Field restored |

### 5.4 Error States

#### TC-UI-009: Load Error

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Database error simulated | Error state shown |
| 2 | Message displayed | "Failed to load cards" |
| 3 | Retry button | Shown and functional |
| 4 | Tap retry | Reload attempted |

#### TC-UI-010: Save Error

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Simulate storage full | Save attempted |
| 2 | Error shown | "Storage full. Free up space." |
| 3 | Data not lost | Unsaved data remains in UI |
| 4 | Retry after freeing space | Save succeeds |

---

## 6. Performance Testing

### 6.1 Performance Thresholds

| Metric | Target | Maximum Acceptable |
|--------|--------|-------------------|
| App cold start | <2 seconds | 3 seconds |
| App warm start | <500ms | 1 second |
| OCR processing (single image) | <3 seconds | 5 seconds |
| Card save operation | <500ms | 1 second |
| Card list load (100 cards) | <1 second | 2 seconds |
| Image load (thumbnail) | <100ms | 200ms |
| Image load (full) | <500ms | 1 second |
| UI frame rate | 60fps | 55fps minimum |
| Memory (idle) | <80MB | 150MB |
| Memory (scanning) | <200MB | 300MB |
| Memory (list 100 cards) | <120MB | 200MB |

### 6.2 Performance Test Cases

#### TC-PERF-001: OCR Processing Time

| Device Tier | Card Type | Target | Measurement Method |
|-------------|-----------|--------|-------------------|
| High-end (Pixel 7) | Clear English | <2s | Instrumented timer |
| High-end | Mixed script | <3s | Instrumented timer |
| Mid-range (Galaxy A52) | Clear English | <3s | Instrumented timer |
| Low-end (Redmi 9A) | Clear English | <5s | Instrumented timer |

#### TC-PERF-002: Memory During Scan

| Step | Action | Expected Memory |
|------|--------|-----------------|
| 1 | App idle on home | <80MB |
| 2 | Open camera | <150MB |
| 3 | Capture image | <200MB (peak) |
| 4 | OCR processing | <250MB (peak) |
| 5 | After save, return home | <100MB |

#### TC-PERF-003: Scroll Performance

| Scenario | Card Count | Target FPS |
|----------|------------|------------|
| Light scrolling | 100 | 60fps |
| Fast fling | 100 | 58fps minimum |
| With images loading | 100 | 55fps minimum |
| 1000 cards | 1000 | 55fps minimum |

#### TC-PERF-004: Battery Consumption

| Test Duration | Scenario | Max Battery Drain |
|---------------|----------|-------------------|
| 10 minutes | Camera active | 5% |
| 1 hour | Browsing cards | 3% |
| 24 hours | App in background | 0.5% |

#### TC-PERF-005: Low-End Device Behavior

| Device | Scenario | Expected Behavior |
|--------|----------|-------------------|
| Redmi 9A (2GB RAM) | Normal use | Functional, slower OCR |
| Redmi 9A | 500 cards | Pagination or lazy loading works |
| Redmi 9A | Large image | Compressed before processing |

---

## 7. Offline & Error Handling Tests

### 7.1 Offline Functionality

#### TC-OFFLINE-001: Airplane Mode Operation

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Enable airplane mode | No network |
| 2 | Launch app | App opens normally |
| 3 | Scan new card | Scan works |
| 4 | OCR processes | Processing works (on-device ML Kit) |
| 5 | Save card | Saves to local storage |
| 6 | Edit card | Edit works |
| 7 | Delete card | Delete works |
| 8 | No network error shown | App doesn't complain about network |

#### TC-OFFLINE-002: No Network Calls Verification

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Use network monitoring proxy | All traffic logged |
| 2 | Use app extensively | Scan, save, edit, delete |
| 3 | Review network log | Zero outgoing requests |

### 7.2 Permission Handling

#### TC-PERM-001: Camera Permission Denied

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Deny camera permission | Permission denied |
| 2 | Tap "Scan" | Permission explanation shown |
| 3 | Tap "Grant Permission" | System permission dialog |
| 4 | Deny again | Graceful message; gallery option offered |
| 5 | "Permanently denied" | Settings deep link offered |

#### TC-PERM-002: Storage Permission Denied

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Deny storage permission | Permission denied |
| 2 | Try to save card | Error: "Storage permission required" |
| 3 | Option to grant | Settings link provided |

### 7.3 OCR Engine Failure

#### TC-ERROR-001: OCR Initialization Failure

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Simulate ML Kit init failure | Failure condition |
| 2 | Attempt scan | Error message shown |
| 3 | Retry option | Available |
| 4 | App remains stable | No crash |

#### TC-ERROR-002: OCR Processing Timeout

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Extremely complex image | Processing starts |
| 2 | Processing exceeds 30s | Timeout triggered |
| 3 | Message shown | "Processing took too long. Try with clearer image." |
| 4 | Retry option | Available |

### 7.4 Crash Recovery

#### TC-CRASH-001: Crash During Scan

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Start scanning | Camera open |
| 2 | Simulate crash (adb kill) | App crashes |
| 3 | Relaunch app | App opens to home |
| 4 | Temp files cleaned | No orphan camera files |
| 5 | Previous data intact | Existing cards preserved |

#### TC-CRASH-002: Crash During Save

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Fill review screen | Ready to save |
| 2 | Tap save, immediately kill app | Mid-operation crash |
| 3 | Relaunch app | App opens normally |
| 4 | Data state | Either fully saved or not at all |
| 5 | No partial state | Database consistent |

---

## 8. Security & Privacy Tests

### 8.1 Data Protection

#### TC-SEC-001: No Data Leakage to Logs

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Enable verbose logging | Logs captured |
| 2 | Scan card with PII | Name, phone, email extracted |
| 3 | Review logs | No PII in log output |
| 4 | Check crash reports | No PII in stack traces |

#### TC-SEC-002: Secure File Storage

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Save cards with images | Files created |
| 2 | Check file location | App-private directory |
| 3 | Try external app access | Files not accessible |
| 4 | Rooted device check | Files in app sandbox |

#### TC-SEC-003: No Unintended Network Calls

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Monitor with Charles/Fiddler | Proxy configured |
| 2 | Full app usage session | All features used |
| 3 | Network log review | Zero external calls |
| 4 | DNS query check | No analytics/tracking domains |

### 8.2 Data Deletion

#### TC-SEC-004: Complete Data Deletion

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Save 5 cards | Data exists |
| 2 | Delete each card | Deletion confirmed |
| 3 | Verify database | All records removed |
| 4 | Verify file system | All images deleted |
| 5 | Verify no recovery | Data not recoverable |

#### TC-SEC-005: App Uninstall Cleanup

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Save cards with data | Data exists |
| 2 | Uninstall app | App removed |
| 3 | Check app data directory | Directory removed |
| 4 | Reinstall app | Fresh start; no old data |

### 8.3 Privacy Compliance

#### TC-SEC-006: No Third-Party SDKs Leaking Data

| Check | Expected |
|-------|----------|
| Google ML Kit | Processes locally; no cloud upload |
| Crash reporting | No PII in reports |
| Analytics | None present (offline app) |
| Ad SDKs | None present |

---

## 9. Automation Strategy

### 9.1 Test Pyramid

```
                    ┌─────────────────┐
                    │   E2E Tests     │  10%
                    │  (Integration)  │  ~20 tests
                    ├─────────────────┤
                    │  Widget Tests   │  30%
                    │   (UI Logic)    │  ~100 tests
                    ├─────────────────┤
                    │   Unit Tests    │  60%
                    │  (Business      │  ~300 tests
                    │   Logic)        │
                    └─────────────────┘
```

### 9.2 Unit Test Coverage Plan

| Module | Coverage Target | Priority |
|--------|-----------------|----------|
| Field Classifier | 95% | P0 |
| OCR Service | 90% | P0 |
| Card Repository | 90% | P0 |
| Business Entities | 85% | P1 |
| State Providers | 85% | P1 |
| Mappers | 80% | P2 |
| Utilities | 75% | P2 |

### 9.3 Widget Test Coverage

| Screen | Test Count | Coverage |
|--------|------------|----------|
| Home Screen | 15 | 85% |
| Scan Screen | 20 | 80% |
| Detail Screen | 15 | 85% |
| Edit Screen | 20 | 85% |
| Review Sheet | 15 | 80% |

### 9.4 Integration Test Scenarios

| Scenario | Description |
|----------|-------------|
| IT-001 | Full scan flow: Camera → OCR → Review → Save |
| IT-002 | Edit flow: Open card → Edit → Save → Verify |
| IT-003 | Delete flow: Open card → Delete → Confirm → Verify |
| IT-004 | Gallery import flow: Gallery → OCR → Save |
| IT-005 | Multi-card management: Create 10 → Scroll → Delete 5 |

### 9.5 Mocking Strategy

```dart
// Camera Mock
class MockCameraController extends Mock implements CameraController {
  @override
  Future<XFile> takePicture() async {
    return XFile('test/fixtures/sample_card.jpg');
  }
}

// OCR Service Mock
class MockOcrService extends Mock implements OcrService {
  @override
  Future<Either<Failure, ExtractionResult>> extractText({
    required String imagePath,
    required CardSide side,
  }) async {
    return Right(ExtractionResult(
      rawText: 'John Smith\nSoftware Engineer\njohn@example.com',
      textBlocks: [...],
      languages: {DetectedLanguage.english},
    ));
  }
}

// Repository Mock
class MockCardRepository extends Mock implements CardRepository {
  final List<BusinessCard> _cards = [];
  
  @override
  Future<Either<Failure, List<BusinessCard>>> getAllCards() async {
    return Right(_cards);
  }
}
```

### 9.6 Golden Tests for UI

```dart
testWidgets('Card list item matches golden', (tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        cardsProvider.overrideWith((ref) => MockCardsNotifier()),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const HomeScreen(),
      ),
    ),
  );
  
  await expectLater(
    find.byType(CardListItem),
    matchesGoldenFile('goldens/card_list_item.png'),
  );
});
```

### 9.7 CI/CD Integration

```yaml
# .github/workflows/test.yml
name: Test Suite

on: [push, pull_request]

jobs:
  unit-tests:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.10.7'
      - run: flutter pub get
      - run: flutter test --coverage
      - uses: codecov/codecov-action@v3
        with:
          files: coverage/lcov.info

  widget-tests:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter test test/widget/

  golden-tests:
    runs-on: macos-latest  # Consistent font rendering
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter test --update-goldens test/golden/

  integration-tests:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter drive --target=test_driver/app.dart
```

---

## 10. Bug Reporting Format

### Standard Bug Template

```markdown
## Bug Report

### Title
[BUG-XXX] Brief description of the issue

### Environment
- **App Version:** 1.0.0 (Build 1)
- **Device:** Pixel 7
- **OS:** Android 14 (API 34)
- **Language:** English
- **Network:** Offline

### Steps to Reproduce
1. Open the app
2. Tap "Scan" button
3. Capture a business card
4. Wait for OCR processing
5. Observe the error

### Expected Result
OCR processing completes within 5 seconds and displays extracted fields.

### Actual Result
OCR processing hangs indefinitely with no error message. App becomes unresponsive.

### Severity
**P1 - High** (Core functionality broken)

### Frequency
Reproducible: 8/10 attempts

### Screenshots/Recordings
[Attach screenshots or screen recording]

### Logs
```
E/flutter: OCR timeout at TextRecognizer.process()
E/flutter: Stack trace:
    ...
```

### Additional Context
- Issue occurs only with images larger than 4000x3000
- Workaround: Use smaller images

### Attachments
- [ ] Test image that reproduces the issue
- [ ] Full logcat output
- [ ] Screen recording
```

### Severity Definitions

| Severity | Definition | Response Time |
|----------|------------|---------------|
| **P0 - Critical** | App crash, data loss, security vulnerability | Immediate fix |
| **P1 - High** | Core feature broken, no workaround | Fix before release |
| **P2 - Medium** | Feature partially broken, workaround exists | Fix in next sprint |
| **P3 - Low** | Minor issue, cosmetic, edge case | Backlog |

---

## 11. Risk Analysis

### Risk Register

| ID | Risk | Probability | Impact | Risk Score | Mitigation |
|----|------|-------------|--------|------------|------------|
| R001 | OCR accuracy below 90% on stylized fonts | High | Medium | 6 | Confidence thresholds; manual correction |
| R002 | Bengali script recognition failures | Medium | High | 6 | Extensive Bengali test data; user feedback loop |
| R003 | Memory crash on low-end devices | Medium | High | 6 | Image compression; memory monitoring |
| R004 | Database corruption | Low | Critical | 5 | WAL mode; backup mechanism |
| R005 | Camera permission issues on Android 14+ | Medium | Medium | 4 | Updated permission handling |
| R006 | Performance degradation with 1000+ cards | Medium | Medium | 4 | Pagination; lazy loading |
| R007 | Image storage space exhaustion | Low | Medium | 3 | Compression; cleanup prompts |

### Risk Matrix

```
         │ Low      Medium    High
─────────┼─────────────────────────
Critical │          R004
         │
High     │          R002      R001
         │          R003
         │
Medium   │ R007     R005      
         │          R006
         │
Low      │
```

---

## 12. Release Readiness Checklist

### Pre-Release Checklist

#### Code Quality
- [ ] All unit tests passing (300+ tests)
- [ ] All widget tests passing (100+ tests)
- [ ] All integration tests passing (5 scenarios)
- [ ] Code coverage > 80%
- [ ] No critical/high lint warnings
- [ ] Static analysis clean

#### Functional Testing
- [ ] All P0 test cases executed and passed
- [ ] All P1 test cases executed and passed
- [ ] 80% of P2 test cases passed
- [ ] Multilingual testing complete (EN, BN, HI)
- [ ] Edge case testing complete

#### Performance Testing
- [ ] Cold start < 3 seconds (all devices)
- [ ] OCR processing < 5 seconds (all devices)
- [ ] Memory usage < 300MB peak
- [ ] 60fps maintained during scroll
- [ ] No memory leaks detected

#### Security & Privacy
- [ ] No network calls verified
- [ ] Data stored in app-private directory
- [ ] No PII in logs
- [ ] Complete data deletion verified

#### Device Compatibility
- [ ] Android 10-14 tested
- [ ] iOS 15-17 tested
- [ ] Low-end device tested
- [ ] Tablet tested (if supported)

#### Documentation
- [ ] User documentation complete
- [ ] API documentation complete
- [ ] Known issues documented
- [ ] Release notes prepared

### Sign-Off Matrix

| Role | Name | Sign-Off Date | Status |
|------|------|---------------|--------|
| QA Lead | | | ⬜ Pending |
| Dev Lead | | | ⬜ Pending |
| Product Owner | | | ⬜ Pending |
| Security | | | ⬜ Pending |

### Go/No-Go Criteria

| Criteria | Threshold | Status |
|----------|-----------|--------|
| P0 bugs open | 0 | ⬜ |
| P1 bugs open | 0 | ⬜ |
| P2 bugs open | < 5 | ⬜ |
| Test pass rate | > 95% | ⬜ |
| Crash rate (beta) | < 0.1% | ⬜ |
| User satisfaction (beta) | > 4.0/5.0 | ⬜ |

---

## Appendix A: Test Data Requirements

### Business Card Test Set

| Card ID | Description | Languages | Special Features |
|---------|-------------|-----------|------------------|
| TC-001 | Standard US card | EN | Clean, standard fonts |
| TC-002 | Stylized font card | EN | Decorative company name |
| TC-003 | Multi-phone card | EN | 3 phone numbers |
| TC-004 | Bengali card | BN | Full Bengali text |
| TC-005 | Hindi card | HI | Full Devanagari |
| TC-006 | English+Bengali | EN+BN | Mixed scripts |
| TC-007 | English+Hindi | EN+HI | Mixed scripts |
| TC-008 | Logo-heavy card | EN | Large logo near text |
| TC-009 | Vertical layout | EN | Japanese-style |
| TC-010 | Small text card | EN | 6pt legal text |

---

## Appendix B: Test Environment Setup

```bash
# Android Emulator Setup
flutter emulators --launch Pixel_7_API_34

# iOS Simulator Setup
open -a Simulator

# Run Unit Tests
flutter test

# Run Widget Tests
flutter test test/widget/

# Run Integration Tests
flutter drive --target=test_driver/app.dart

# Generate Coverage Report
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html

# Run on Physical Device
flutter run -d <device_id>
```

---

*Document End - Business Card Scanner Test Strategy v1.0.0*
