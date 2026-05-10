-----------------------------------------------------------------
-- 1. Target Acquisition Reliability
-- Insight: Evaluates the reliability of the YOLO AI model by 
-- counting only high-confidence detections (>85%) per object class.
-- ---------------------------------------------------------
select object_class, COUNT(*) as total_detections 
from ai_detections
where yolo_confidence > 0.85
group by object_class;


-- ---------------------------------------------------------
-- 2. Tactical Signal Integrity & Jamming Detection
-- Insight: Identifies operational zones with severe signal 
-- degradation (average worse than -75 dBm) indicating potential 
-- interference or poor antenna coverage.
-- ---------------------------------------------------------
select mission_id, ROUND(AVG(signal_strength_dbm), 2) as avg_signal
from telemetry_logs
group by mission_id
HAVING ROUND(AVG(signal_strength_dbm), 2) < -75;


-- ---------------------------------------------------------
-- 3. Drone Energy Consumption Analysis
-- Insight: Calculates the exact battery drain per UAV unit 
-- during a specific operation to optimize future flight planning.
-- ---------------------------------------------------------
select drone_id, MAX(battery_percentage) - MIN(battery_percentage) as battery_consumed 
from telemetry_logs
where mission_id = 1
group by drone_id;


-- ---------------------------------------------------------
-- 4. Hardware Thermal Stress Test
-- Insight: Identifies companion computers (Raspberry Pi) exceeding 
-- safe operational temperatures (>80°C) to prevent thermal throttling.
-- ---------------------------------------------------------
select b.companion_computer, COUNT(*) as total_log 
from telemetry_logs a
inner join drones b on b.drone_id = a.drone_id
where a.pi_cpu_temp_c > 80
group by b.companion_computer;


-- ---------------------------------------------------------
-- 5. Autonomous Navigation Failure Rate (VSLAM)
-- Insight: Calculates the exact percentage of time each drone 
-- flew "blind" without visual navigation, relying on backup sensors.
-- ---------------------------------------------------------
with DroneStats as (
    select 
        drone_id,
        CasE when vslam_active = FALSE then 1.0 else 0.0 end as fail_flag
    from telemetry_logs
)
select 
    drone_id, 
    ROUND(AVG(fail_flag), 3) as vslam_failure_rate
from DroneStats
group by drone_id;


-- ---------------------------------------------------------
-- 6. Maximum Velocity Tracking
-- Insight: Isolates the peak speed reached in each mission and 
-- identifies which specific drone achieved it using Window Functions.
-- ---------------------------------------------------------
with RankedSpeeds as (
    select 
        mission_id,
        drone_id,
        speed_kmh, 
        RANK() over (partition by mission_id order by speed_kmh desc) as ranking
    from telemetry_logs
)
select mission_id, drone_id, speed_kmh 
from RankedSpeeds
where ranking = 1;


-- ---------------------------------------------------------
-- 7. Flight Time Aggregation (UDF)
-- Insight: Custom function that converts raw 1Hz telemetry data 
-- into total operational flight minutes per drone unit.
-- ---------------------------------------------------------
create or replace function get_drone_flight_time(p_drone_id integer)
returns numeric
as $$
declare
    minutes numeric;
begin
    select COUNT(*) / 60.0 INTO minutes 
    from telemetry_logs
    where drone_id = p_drone_id;

    return minutes;
end;
$$ language plpgsql;


-- ---------------------------------------------------------
-- 8. AI Confidence Evaluation (UDF)
-- Insight: Automates the decision process to retrain the AI model 
-- based on mission confidence thresholds.
-- ---------------------------------------------------------
create or replace function evaluate_ai_accuracy(p_mission_id integer)
returns varchar
as $$
declare
    yolo numeric;
    results varchar;
begin
    select ROUND(AVG(yolo_confidence), 2) INTO yolo 
    from ai_detections
    where mission_id = p_mission_id;
    
    if (yolo > 0.80) THEN
        results = 'High Accuracy';
    ELSE 
        results = 'Needs Retraining';
    end if;
    
    return results;
end;
$$ language plpgsql;


-- ---------------------------------------------------------
-- 9. Emergency Alert System (Stored Procedure)
-- Insight: Automates the flagging of dangerous states by inserting 
-- telemetry of falling drones (high altitude + critically low battery) 
-- into a temporary alert table.
-- ---------------------------------------------------------
create or replace PROCEDURE sp_flag_critical_telemetry()
as $$
begin
    CREATE TEMP TABLE if NOT EXISTS critical_alerts(
        id_alert SERIAL,
        altitude_m numeric,
        battery_percentage integer
    );

    INSERT INTO critical_alerts(altitude_m, battery_percentage)
    select altitude_m, battery_percentage 
    from telemetry_logs
    where battery_percentage < 15 AND altitude_m > 50;
end;
$$ language plpgsql;


-- ---------------------------------------------------------
-- 10. Automated Post-Mission Reporting (Stored Procedure)
-- Insight: Generates a quick console debrief of critical mission 
-- stats for immediate commander review.
-- ---------------------------------------------------------
create or replace PROCEDURE sp_mission_debrief(p_mission_id INT)
as $$
declare
    total_logger integer;
    battery_minimum integer;
    person_total integer;
begin
    select COUNT(*), MIN(battery_percentage) INTO total_logger, battery_minimum 
    from telemetry_logs 
    where mission_id = p_mission_id;
    
    select COUNT(*) INTO person_total 
    from ai_detections 
    where object_class = 'Person' AND mission_id = p_mission_id;

    RAISE NOTICE 'Mission % Debrief: Total logs = %, Minimum battery = %%%, Total "Person" detections = %', 
                 p_mission_id, total_logger, battery_minimum, person_total;
end;
$$ language plpgsql;