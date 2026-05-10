
--- Script of python for creating tables and inserting data into PostgreSQL for the drone tactical database.
--- This script will create the necessary tables and populate them with simulated data for drones, missions, telemetry logs, and AI detections.

import random
import psycopg2
from psycopg2 import extras
from datetime import datetime, timedelta

# --- Database Configuration ---
# Change DB_PASS to your pgAdmin password
DB_HOST = "localhost"
DB_NAME = "drone_tactical_db" 
DB_USER = "postgres"
DB_PASS = "admin" # <-- CHANGE THIS
DB_PORT = "5432"

# --- Simulation Configuration ---
NUM_DRONES = 5
NUM_MISSIONS = 10
LOGS_PER_MISSION = 3600 # 1 hour of flight per mission = 36,000 rows total

def create_tables(cursor):
    print("Dropping old tables if they exist...")
    cursor.execute("""
        DROP TABLE IF EXISTS ai_detections CASCADE;
        DROP TABLE IF EXISTS telemetry_logs CASCADE;
        DROP TABLE IF EXISTS missions CASCADE;
        DROP TABLE IF EXISTS drones CASCADE;
    """)
    
    print("Creating tables...")
    cursor.execute("""
        CREATE TABLE drones (
            drone_id INT PRIMARY KEY,
            model_name VARCHAR(50),
            companion_computer VARCHAR(50),
            max_battery_mah INT,
            anti_jammer_equipped BOOLEAN
        );

        CREATE TABLE missions (
            mission_id INT PRIMARY KEY,
            mission_type VARCHAR(50),
            zone_name VARCHAR(100),
            start_time TIMESTAMP,
            end_time TIMESTAMP,
            status VARCHAR(20)
        );

        CREATE TABLE telemetry_logs (
            log_id BIGSERIAL PRIMARY KEY,
            drone_id INT REFERENCES drones(drone_id),
            mission_id INT REFERENCES missions(mission_id),
            timestamp TIMESTAMP,
            altitude_m DECIMAL(5,2),
            speed_kmh DECIMAL(5,2),
            battery_percentage INT,
            signal_strength_dbm INT,
            pi_cpu_temp_c DECIMAL(4,2),
            vslam_active BOOLEAN,
            latitude DECIMAL(9,6),
            longitude DECIMAL(9,6)
        );

        CREATE TABLE ai_detections (
            detection_id BIGSERIAL PRIMARY KEY,
            drone_id INT REFERENCES drones(drone_id),
            mission_id INT REFERENCES missions(mission_id),
            timestamp TIMESTAMP,
            object_class VARCHAR(50),
            yolo_confidence DECIMAL(4,3),
            latitude DECIMAL(9,6),
            longitude DECIMAL(9,6)
        );
    """)

def generate_and_insert_data(cursor):
    # 1. Generate & Insert Drones
    print("Inserting Drones...")
    drones_data = []
    for i in range(1, NUM_DRONES + 1):
        pi = random.choice(['Raspberry Pi 4', 'Raspberry Pi 5'])
        jammer = random.choice([True, False])
        drones_data.append((i, f'Quad_Scout_v{i}', pi, 5000, jammer))
    
    extras.execute_values(cursor, 
        "INSERT INTO drones (drone_id, model_name, companion_computer, max_battery_mah, anti_jammer_equipped) VALUES %s", 
        drones_data)

    # 2. Generate & Insert Missions
    print("Inserting Missions...")
    missions_data = []
    start_date = datetime(2026, 5, 1, 8, 0, 0)
    for i in range(1, NUM_MISSIONS + 1):
        m_type = random.choice(['Search and Rescue', 'Perimeter Security', 'Reconnaissance'])
        end_date = start_date + timedelta(hours=1)
        missions_data.append((i, m_type, f'Sector_{random.randint(1,5)}', start_date, end_date, 'Completed'))
        start_date += timedelta(days=1)

    extras.execute_values(cursor, 
        "INSERT INTO missions (mission_id, mission_type, zone_name, start_time, end_time, status) VALUES %s", 
        missions_data)

    # 3. Generate & Insert Telemetry and AI Detections (The Big Data part)
    print("Generating Telemetry and AI Logs (This might take a few seconds)...")
    telemetry_data = []
    ai_data = []
    start_date = datetime(2026, 5, 1, 8, 0, 0)
    
    for mission_id in range(1, NUM_MISSIONS + 1):
        for drone_id in range(1, NUM_DRONES + 1):
            current_time = start_date + timedelta(days=mission_id-1)
            battery = 100.0
            
            for _ in range(LOGS_PER_MISSION):
                altitude = round(random.uniform(10.0, 120.0), 2)
                speed = round(random.uniform(0.0, 60.0), 2)
                battery = max(0, battery - random.uniform(0.01, 0.05))
                signal = random.randint(-90, -40)
                temp = round(random.uniform(45.0, 85.0), 2)
                vslam = random.random() > 0.05
                lat = round(random.uniform(10.100000, 10.200000), 6)
                lon = round(random.uniform(-68.000000, -67.900000), 6)
                
                telemetry_data.append((drone_id, mission_id, current_time, altitude, speed, int(battery), signal, temp, vslam, lat, lon))
                
                if random.random() < 0.02:
                    obj = random.choice(['Person', 'Vehicle', 'Hazard'])
                    conf = round(random.uniform(0.50, 0.99), 3)
                    ai_data.append((drone_id, mission_id, current_time, obj, conf, lat, lon))
                
                current_time += timedelta(seconds=1)
    
    print(f"Inserting {len(telemetry_data)} Telemetry logs...")
    extras.execute_values(cursor, 
        "INSERT INTO telemetry_logs (drone_id, mission_id, timestamp, altitude_m, speed_kmh, battery_percentage, signal_strength_dbm, pi_cpu_temp_c, vslam_active, latitude, longitude) VALUES %s", 
        telemetry_data, page_size=10000)

    print(f"Inserting {len(ai_data)} AI Detection logs...")
    extras.execute_values(cursor, 
        "INSERT INTO ai_detections (drone_id, mission_id, timestamp, object_class, yolo_confidence, latitude, longitude) VALUES %s", 
        ai_data, page_size=10000)

def main():
    conn = None
    try:
        print("Connecting to PostgreSQL...")
        conn = psycopg2.connect(
            host=DB_HOST,
            database=DB_NAME,
            user=DB_USER,
            password=DB_PASS,
            port=DB_PORT
        )
        conn.autocommit = False # We will commit manually at the end
        cursor = conn.cursor()
        
        create_tables(cursor)
        generate_and_insert_data(cursor)
        
        conn.commit()
        print("✅ SUCCESS! All data inserted into PostgreSQL.")
        
    except Exception as e:
        if conn:
            conn.rollback()
        print(f"❌ Error: {e}")
    finally:
        if conn:
            cursor.close()
            conn.close()
            print("Database connection closed.")

if __name__ == "__main__":
    main()

---Tables creation SQL (for reference, this is what the above Python script creates)
-- 1. Drones Table (Hardware configuration)
CREATE TABLE drones (
    drone_id SERIAL PRIMARY KEY,
    model_name VARCHAR(50),
    companion_computer VARCHAR(50), -- e.g., 'Raspberry Pi 4', 'Jetson Nano'
    max_battery_mah INT,
    anti_jammer_equipped BOOLEAN
);

-- 2. Missions Table (Tactical operations)
CREATE TABLE missions (
    mission_id SERIAL PRIMARY KEY,
    mission_type VARCHAR(50), -- 'Search and Rescue', 'Perimeter Security', etc.
    zone_name VARCHAR(100),
    start_time TIMESTAMP,
    end_time TIMESTAMP,
    status VARCHAR(20)
);

-- 3. Telemetry Logs (The BIG DATA table - generates rows every second)
CREATE TABLE telemetry_logs (
    log_id BIGSERIAL PRIMARY KEY,
    drone_id INT REFERENCES drones(drone_id),
    mission_id INT REFERENCES missions(mission_id),
    timestamp TIMESTAMP,
    altitude_m DECIMAL(5,2),
    speed_kmh DECIMAL(5,2),
    battery_percentage INT,
    signal_strength_dbm INT, -- To measure interference/jamming
    pi_cpu_temp_c DECIMAL(4,2), -- Thermal throttling check
    vslam_active BOOLEAN, -- Visual SLAM navigation status
    latitude DECIMAL(9,6),
    longitude DECIMAL(9,6)
);

-- 4. AI Vision Detections (YOLO AI logs)
CREATE TABLE ai_detections (
    detection_id BIGSERIAL PRIMARY KEY,
    drone_id INT REFERENCES drones(drone_id),
    mission_id INT REFERENCES missions(mission_id),
    timestamp TIMESTAMP,
    object_class VARCHAR(50), -- 'Person', 'Vehicle', 'Hazard'
    yolo_confidence DECIMAL(4,3), -- 0.000 to 1.000
    latitude DECIMAL(9,6),
    longitude DECIMAL(9,6)
);
