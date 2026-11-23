---
title: "VeriDex ADA Application Manual"
subtitle: "Cross-Platform Accessibility Auditing Platform & Remediation Application"
author: "VeriDex Solutions Engineering Team"
date: "November 2026"
geometry: margin=1in
toc: true
toc-depth: 3
numbersections: true
colorlinks: true
linkcolor: blue
urlcolor: blue
---

\newpage

# Executive Summary & Platform Overview

## Introduction

**VeriDex ADA** is an enterprise-grade digital accessibility platform engineered to automate compliance verification, generate legal-grade compliance reports, and deliver client-side accessibility remediation. It addresses the practical, technical, and regulatory requirements of the **Web Content Accessibility Guidelines (WCAG 2.1 Level A & AA)**, the **Americans with Disabilities Act (ADA Title III)**, and **Section 508**.

The platform is delivered across two integrated solutions:
1. **The Core Auditing Backend (`veridex_ada_server`)**: A high-performance ASP.NET Core (.NET 10) REST API engine leveraging headless Chromium browser automation (Microsoft Playwright) and the industry-standard axe-core accessibility engine. It supports Single-Page and Site-Wide Multi-Page BFS crawling (up to 50 pages), calculates transparent severity-weighted compliance scores (0–100), and renders downloadable vector A4 PDF reports.
2. **The Cross-Platform Application (`veridex_ada_app`)**: A cross-platform Flutter application (supporting Mobile, Tablet, Desktop, and Web) providing full feature parity with the web dashboard, complete with live audit polling, interactive multi-page breakdown tables, violation selector inspectors, direct PDF report downloads, and an interactive accessibility accommodation sandbox.

## Business Value & Legal Imperative

In the modern digital economy, web accessibility is both a legal mandate and an economic imperative:
- **Market Expansion:** Over 1.3 billion individuals globally live with recognized disabilities. Their collective disposable purchasing power exceeds \$13 trillion.
- **Litigation Risk Mitigation:** Thousands of federal and state lawsuits are filed each year in the United States alone under ADA Title III against companies whose websites fail basic accessibility requirements. Average settlement and defense costs routinely range from \$25,000 to over \$150,000.
- **Corporate Responsibility & Brand Reputation:** Demonstrable adherence to WCAG 2.1 Level A & AA protects brand equity and ensures equal access for all customers, employees, and stakeholders.

---

# Non-Technical User Guide & Feature Walkthrough

The VeriDex ADA application provides an intuitive interface tailored for business leaders, product managers, quality assurance engineers, and compliance officers.

## Dashboard Overview Screen

The Overview screen serves as the operational command center:
- **Live Platform Metrics:**
  - **Total Audits Performed:** Cumulative count of all accessibility scans recorded in the repository.
  - **Average Compliance Score:** Mean compliance rating (0–100) across all completed scans.
  - **Scans in Last 24 Hours:** Frequency indicator tracking recent compliance activity.
- **Quick Action Triggers:** Instant access buttons to launch a new audit or generate the embeddable widget snippet.
- **Enterprise Capabilities Summary:** Highlights the four architectural pillars: Real Browser Telemetry, Multi-Tier Security, Heuristic Scoring, and Instant Widget Remediation.
- **Latest Activity Card:** Displays the most recent audit with target URL, compliance score pill, and a direct "View Report" button.

## Initiating a New Accessibility Audit

The New Audit screen enables users to launch automated evaluations:
1. **Target Website URL:** Enter any public website address (e.g., `https://example.com`). Quick-test chips (`example.com`, `news.ycombinator.com`, `w3.org`) are provided for rapid testing.
2. **Audit Scope & Crawl Depth:**
   - **Single Page (~2–4s):** Audits solely the specified landing URL.
   - **Quick Crawl (3 Pages):** Audits the homepage plus two key internal subpages discovered via BFS crawling.
   - **Standard Crawl (5 Pages):** Evaluates the homepage and up to four internal subpages.
   - **Deep Crawl (10 Pages):** Comprehensive multi-page site evaluation.
   - **Full Site Crawl (50 Pages):** In-depth site-wide evaluation across all discovered sections.
3. **Audit Execution:** Tapping "Start Audit" submits the scan to the backend engine and immediately transitions to the Results screen to display live progress.

## Interpreting Audit Results

When an audit completes, the Results screen renders comprehensive compliance intelligence:
- **Score Gauge (0–100):**
  - **90–100 (Excellent):** Green indicator. Exemplary WCAG compliance with minimal or no critical barriers.
  - **70–89 (Good):** Amber indicator. High baseline usability with minor or moderate issues.
  - **50–69 (Fair):** Orange indicator. Significant accessibility barriers requiring remediation.
  - **0–49 (Poor):** Red indicator. Critical barriers that prevent users with disabilities from navigating or completing tasks.
- **Multi-Page Breakdown Table:** For multi-page crawls, an interactive breakdown displays each audited route's page title, URL, individual score pill, violation count, pass count, and audit duration.
- **Violations Catalog & Filter:**
  - Filter violations by impact: **Critical**, **Serious**, **Moderate**, or **Minor**.
  - Review technical descriptions, number of affected DOM nodes, and rule guidelines.
  - Expandable **Target Selector Inspector**: Inspects exact CSS selectors (e.g., `[/about] button.cta-btn`) and specific failure summaries.
  - Direct **"Learn more"** links to W3C / Deque University documentation.
- **Download PDF Report:** A prominent action button in the top header downloads the vector A4 PDF report generated by the server.

## Managing Scan History

The History screen archives all past audits:
- **Search & Filter:** Instantly filter audits by URL or domain name.
- **Audit Cards:** Summarize timestamp, target domain, status badge, score pill, and violation/pass counts.
- **Direct Actions per Audit:**
  - **Download PDF:** Directly triggers binary report download without re-running the scan.
  - **View Report:** Opens the full interactive diagnostic breakdown.
  - **Delete:** Permanently purges the specific scan record after user confirmation.
- **Bulk Clear:** A "Delete All" action permits administrators to clear the entire audit repository.

## Deploying the Embeddable Remediation Widget

The Install Widget screen empowers website owners to provide immediate accommodations to visitors:
- **Deployment Configuration:** Customizes the hosted engine base URL and chooses the floating dock trigger position (`bottom-right`, `bottom-left`, `top-right`, `top-left`).
- **One-Click Code Generator:** Produces the optimized HTML `<script>` embed snippet with a single-click "Copy to Clipboard" button.
- **Interactive Remediation Sandbox:** A live in-app test bed allowing users to toggle and experience all 8 accessibility modifications:
  1. **Text Scaling:** Increases or decreases font size (-2 to +5 levels).
  2. **High Contrast:** Inverts contrast for visually impaired users.
  3. **Grayscale:** Eliminates color distractions.
  4. **Force Link Underlines:** Clarifies all hyperlinks.
  5. **High-Legibility Font:** Switches to clean, dyslexia-friendly typography.
  6. **Expanded Text Spacing:** Enlarges letter and line spacing.
  7. **High-Visibility Focus Indicators:** Crisp outline for keyboard navigation.
  8. **Motion Suppression:** Disables animations to prevent vestibular triggers.

## Platform Settings & Connection Probe

The Settings screen facilitates connection management:
- **Backend API Base URL:** Allows connecting to remote cloud servers, local development servers (`http://localhost:5000`), or Android emulator hosts (`http://10.0.2.2:5000`).
- **Connection Test:** Evaluates round-trip latency and validates backend health via `GET /api/health`.

---

# Technical Architecture & Engineering Guide

## System Topology & Architecture

```
+-------------------------------------------------------------------------+
|                        VeriDex ADA Client (Flutter)                     |
|                                                                         |
|  [Presentation Screens]  [State Providers]       [Services & Models]   |
|  - OverviewScreen        - ScanProvider (Timer)  - ApiService (HTTP)   |
|  - NewAuditScreen        - WidgetProvider        - SettingsService     |
|  - ScanResultsScreen                             - ScanModels          |
|  - HistoryScreen                                 - AppTheme            |
|  - InstallWidgetScreen                                                  |
|  - SettingsScreen                                                       |
+-------------------------------------------------------------------------+
                                    |
                           REST API | (HTTP JSON)
                                    v
+-------------------------------------------------------------------------+
|                      VeriDex ADA Server (.NET 10)                       |
|                                                                         |
|  - ScansController (/api/scans)       - UrlValidator (SSRF Defense)    |
|  - HealthController (/api/health)     - AccessibilityScanner           |
|  - FileScanRepository (JSON storage)  - Playwright Chromium Automation |
|  - PdfReportGenerator (Vector PDF)    - axe-core in-memory evaluation  |
+-------------------------------------------------------------------------+
```

## Directory & File Organization

The application codebase is structured according to domain-driven Flutter architectural standards:

- **`lib/main.dart`**: Application entry point, asynchronous service initialization, MultiProvider dependency injection, and MaterialApp bootstrapping.
- **`lib/theme/app_theme.dart`**: Official VeriDex Solutions brand design tokens:
  - Midnight Slate: `#080D19` (`bgDark`)
  - Deep Navy Card: `#0F172A` (`bgCard`)
  - Vibrant Orange: `#FF5500` (`primary`)
  - Accent Amber: `#FFA114` (`accent`)
  - Status Indicators: `#10B981` (Success), `#F59E0B` (Warning), `#EF4444` (Error).
- **`lib/models/scan_models.dart`**: Strongly typed data contracts mapping all API payloads (`ScanRequest`, `ScanResponse`, `ScanResult`, `PageScanSummary`, `Violation`, `ViolationNode`, `Pass`, `Incomplete`, `PageMetadata`, `HealthResponse`).
- **`lib/models/widget_preferences.dart`**: State model tracking the 8 accessibility accommodations.
- **`lib/services/api_service.dart`**: Resilient HTTP client managing REST communication, timeouts, error normalization, and PDF URL generation.
- **`lib/services/settings_service.dart`**: Local preference persistence using `shared_preferences`.
- **`lib/providers/scan_provider.dart`**: Centralized change notifier governing audit submissions, active scan monitoring, automatic 2000ms polling, and history synchronization.
- **`lib/providers/widget_provider.dart`**: State notifier governing real-time interactive remediation controls.
- **`lib/screens/`**: UI screens (`main_screen.dart`, `overview_screen.dart`, `new_audit_screen.dart`, `scan_results_screen.dart`, `history_screen.dart`, `install_widget_screen.dart`, `settings_screen.dart`).
- **`lib/widgets/`**: Reusable visual components (`brand_header.dart`, `score_circle.dart`, `status_badge.dart`, `violation_card.dart`, `remediation_preview.dart`).

## State Management & Reactive Polling

Auditing a website with a real headless browser is an asynchronous operation that can take between 2 and 25 seconds depending on page complexity and crawl scope. The Flutter app implements a reactive state machine:

1. When a new audit is dispatched via `startNewAudit(url, maxPages)`, the backend returns an initial `ScanResponse` in `pending` or `scanning` status.
2. `ScanProvider` automatically establishes a `Timer.periodic` cadence polling `GET /api/scans/{id}` every 2000 milliseconds.
3. Upon receiving `completed` or `failed` status, the timer is automatically cancelled, the UI notifies all listeners to render the scorecard and violation catalog, and the historical audit list is refreshed.
4. When the user navigates away or the provider is disposed, `stopPolling()` guarantees that background timers are cleaned up without memory leaks.

## REST API Integration Reference

| Method | Endpoint | Description | Request Body | Response Body |
|---|---|---|---|---|
| `GET` | `/api/health` | Service health & version probe | *None* | `HealthResponse` |
| `POST` | `/api/scans` | Initiates single or multi-page audit | `ScanRequest` | `ScanResponse` |
| `GET` | `/api/scans/{id}` | Retrieves scan status and results | *None* | `ScanResponse` |
| `GET` | `/api/scans` | Lists historical audits (limit supported) | *None* | `List<ScanResponse>` |
| `DELETE` | `/api/scans/{id}` | Deletes a single scan record | *None* | Status 200/204 |
| `DELETE` | `/api/scans` | Clears all stored scan records | *None* | Status 200/204 |
| `GET` | `/api/scans/{id}/report.pdf` | Streams vector A4 PDF audit report | *None* | Binary PDF stream |

## Heuristic Scoring Engine Implementation (v1.0.0)

The scoring algorithm implemented in `AccessibilityScanner.cs` and mirrored in the Flutter application evaluates rule violations with severity weighting and element node limits:

$$\text{Deductions} = \sum_{v \in \text{Violations}} \Big(w_{\text{impact}}(v) \times \min(|v.\text{nodes}|, 5)\Big) + (| \text{Incomplete} | \times 0.2)$$

$$\text{Page Score} = \text{round}\Big(\max\big(0, \, 100 - \text{Deductions}\big)\Big)$$

Where weights $w_{\text{impact}}$ are defined as:
- **Critical:** 10.0 points per node (max 50.0 points per rule)
- **Serious:** 5.0 points per node (max 25.0 points per rule)
- **Moderate:** 2.0 points per node (max 10.0 points per rule)
- **Minor:** 0.5 points per node (max 2.5 points per rule)
- **Incomplete checks:** 0.2 points per incomplete test case

For multi-page site crawls, the aggregate domain score is the arithmetic mean across all successfully audited routes:

$$\text{Domain Score} = \text{round}\left(\frac{1}{P} \sum_{i=1}^{P} \text{Score}_{\text{page } i}\right)$$

---

# Verification, Testing & Deployment

## Unit & Integration Test Suite

The Flutter application includes automated unit and model tests in `test/widget_test.dart`:
- `ScanRequest` serialization verification.
- `ScanResponse` deserialization and null-safety coverage.
- `WidgetPreferences` boundary limits and reset verification.
- `AppTheme` score tier mapping verification.

Execute tests via:
```bash
flutter test
```

Static analysis verification:
```bash
flutter analyze
```

## Running the Complete System Locally

To run the complete platform with both backend and Flutter application:

1. **Launch the Backend API Server:**
   ```bash
   cd veridex-ada/veridex_ada_server/src/VeridexAda.Api
   dotnet run
   ```
   The backend API will start on `http://localhost:5000`.

2. **Launch the Flutter Application:**
   ```bash
   cd veridex_ada_app
   flutter run -d chrome     # For Web browser
   # Or: flutter run -d windows    # For Windows Desktop
   # Or: flutter run              # For connected Android/iOS device
   ```

---

# Frequently Asked Questions & Troubleshooting

### Q1: The Flutter app displays "API Offline" in the top header.
Ensure that the backend server is running (`dotnet run` in `veridex_ada_server/src/VeridexAda.Api`). If running on an Android emulator, change the API Base URL in Settings to `http://10.0.2.2:5000` because `localhost` refers to the emulator's internal loopback.

### Q2: How is the PDF report generated and downloaded?
The backend uses Playwright Chromium's print pipeline to produce vector A4 PDFs formatted with page numbering, executive summary, and technical tables. The Flutter app launches the PDF stream via `url_launcher` when tapping "Download PDF Report".

### Q3: Does the embeddable widget require database configuration?
No. The widget bundle `veridex-ada.js` is entirely self-contained, operates inside a Shadow DOM, and stores visitor accommodations in the browser's `localStorage`.

