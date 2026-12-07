# LabAI Tracker – AI-Powered Lab Equipment Lending App

Mobile app for borrowing and returning college lab equipment: electronics kits, sensors, laptops and workstations. Students borrow with a **QR scan**. On return they take **one photo**, and an object-detection model checks that every component is there and the device is undamaged.

**Course:** Smart Mobile Apps with AI, Kinneret Academic College (solo project)
**Status:** Product Requirements Document v1.2 complete; development in progress (Flutter)

## The problem
- Long lines at the lab desk; students find out only at the desk that an item is taken
- Staff count dozens of small components by hand on every return, so items go missing
- No reliable record of who took what, or in what condition

## Key features
- Real-time catalog and availability (status updates in under 5 seconds)
- QR borrowing in **≤15 seconds**; heavy equipment needs staff approval
- **AI return check:** a YOLO model compares the kit photo with its component list (found / missing / uncertain); for laptops it checks that the screen is on and looks for visible damage
- Flagged returns go to a single staff review queue. The model never blames a student on its own
- 24-hour window to report damage that was already there, reminders, and automatic blocking of overdue students

## Architecture
| Layer | Technology |
|---|---|
| Mobile app | **Flutter / Dart** (Android first, iOS later) |
| Auth, DB, storage, push | Firebase Auth, Cloud Firestore (transactions prevent double lending), Cloud Storage, FCM |
| AI inspection service | **Python, FastAPI, YOLO (Ultralytics)** |

## PRD contents
20 functional requirements (MoSCoW-prioritized), 18 measurable non-functional requirements (performance, security, privacy, WCAG 2.1 AA accessibility, offline mode), 8 user stories with Given/When/Then acceptance criteria, 14 screens with wireframes, a data model, a risk analysis and milestones.

📄 [Read the full PRD (Hebrew)](docs/LabAI_Tracker_PRD_v1.2.pdf)
