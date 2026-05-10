# Autonomous UAV Command Center Intelligence: Tactical Simulation

## 📊 Project Overview
This project delivers a comprehensive data engineering and business intelligence solution for a **Civil Tactical Command Center** managing an autonomous drone fleet. It integrates a high-velocity data pipeline using **Python** for IoT simulation, **PostgreSQL** for big data management, and **Power BI** for real-time tactical visualization.

---

## 📈 Executive Summary
During the simulated operational period, the system processed over **180,000 telemetry logs** and **3,579 AI detections**, representing a high-density IoT environment.

### Key Performance Indicators (KPIs)
* **Total Drones:** 5 Active Units
* **Total Missions:** 10 Tactical Operations
* **Total Flight Time:** 50.0 Hours
* **Data Density:** 18,000 logs per day (1Hz Telemetry)

---

## 🔍 Tactical & Hardware Insights

### 1. Hardware Diagnostics (Thermal & Signal)
* **Thermal Alerts:** 22,600 logs recorded temperatures exceeding critical thresholds. While the average operation remains at **65°C**, spikes over **80°C** indicate thermal throttling risks during high-intensity processing or environmental heat exposure.
* **Signal Integrity:** The fleet maintained an average signal strength of **-65.02 dBm**. 
* **Data Insight:** Analysis confirms a **Stable/Good** connection range with **no significant correlation** between altitude and signal degradation, validating the reliability of the current ground-station antenna array.

### 2. Navigation Reliability (VSLAM)
* **Failure Rate:** **5.07%** total downtime for Visual SLAM (Autonomous Navigation).
* **Operational Risk:** This represents approximately 2.5 hours where drones relied on backup inertial systems or suffered total autonomous blindness. 
* **Recommendation:** Immediate debugging of the VSLAM algorithm and sensor calibration is required to prevent drone loss in GPS-denied environments.

### 3. AI Vision Acquisition (YOLO Nano)
* **Total Detections:** 3,579 targets acquired.
* **Confidence Analysis:** Only **670 detections (18.7%)** achieved a reliability score **> 90%**, with an overall average confidence of **74%**.
* **Recommendation:** The computer vision model requires dataset augmentation for specialized tactical classes to increase reliable target acquisition for safety-critical missions.

---

## 🛠️ Technical Stack
* **Data Engineering:** Python (psycopg2) for bulk data generation and PostgreSQL injection.
* **Database Management:** PostgreSQL (Database Schema Design, Stored Procedures, and UDFs).
* **Business Intelligence:** Power BI (Advanced DAX, Time-series analysis, and Tactical UI/UX).

---

## 🚀 Repository Structure

The project is organized into clear modules for data engineering, analysis, and visualization:

* **`Assets/`**: Visual documentation and walkthroughs.
    * `Dashboard_Screenshots/`: High-resolution images of the Tactical, Hardware, and AI report pages.
    * `Project_Demo.mp4`: A video demonstration of the interactive dashboard.
* **`Scripts/`**: Technical core logic.
    * `01_database_setup.sql`: DDL/DML scripts for the tactical schema.
    * `02_business_queries.sql`: Corrected SQL challenges for mission auditing and hardware stress tests.
    * `03_dax_measures.md`: Full documentation of DAX measures (Total Flight Time, Failure Rates, etc.).
* **`Autonomous-UAV-Analytics.pbix`**: The master Power BI file with the dark-mode tactical interface.
* **`README.md`**: Project overview, tactical analysis, and technical specifications.