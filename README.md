;; README for TCD Campus Simulation Model
;; This simulation is designed to model student movement, location occupancy, and noise levels on a campus map.

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Components
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Locations:
;; - Markers (circle-shaped turtles):
;;   Represent specific campus locations (e.g., libraries, cafes).
;;   Properties:
;;   - location-name: The name of the location (e.g., "Berkeley Library").
;;   - capacity: Maximum capacity of the location.
;;   - current-occupancy: Number of students currently at the location.

;; - Noise Indicators (square-shaped turtles):
;;   Show noise levels at each location. Color-coded as follows:
;;   - Green: Low noise (below 30% occupancy).
;;   - Yellow: Moderate noise (30%-70% occupancy).
;;   - Red: High noise (above 70% occupancy).

;; - Crowd Indicators (triangle-shaped turtles):
;;   Indicate how crowded a location is. Color-coded as follows:
;;   - Green: Less than 40% occupied.
;;   - Yellow: 40%-80% occupied.
;;   - Red: 80%-100% occupied.
;;   - Gray: Full (occupancy > 100%).

;; Students:
;; - Represented as person-shaped turtles.
;; - Properties:
;;   - Black: Actively moving.
;;   - Gray: Stationary at a location.

;; External Factors:
;; - Train Noise: Temporary spikes in noise near specific locations (e.g., "Hamilton Library").
;; - Weather: Impacts student arrival rates (optional, not fully implemented).

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Setup
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Use `setup` to initialize the model:
;; - Import the campus map.
;; - Create location markers, noise indicators, and crowd indicators.
;; - Generate an initial set of students.

;; Command:
;; setup

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Simulation Steps
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; The `go` procedure manages the simulation:
;; 1. `generate-new-students`: Simulates students arriving at campus entrances.
;; 2. `move-students`: Handles student movement to target locations or exits.
;; 3. `update-occupancy`: Updates the number of students at each location.
;; 4. `update-crowd-indicators`: Adjusts crowd indicator colors based on occupancy.
;; 5. `update-noise-indicators`: Updates noise indicator colors dynamically.
;; 6. `simulate-train-noise`: Introduces periodic noise spikes.
;; 7. `reassign-based-on-noise`: Students leave noisy locations for quieter ones.

;; Command:
;; go

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Customization
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; - Modify location capacities, student generation rates, or train noise intervals in the code.
;; - Adjust thresholds for crowd and noise indicators in `update-crowd-indicators` and `update-noise-indicators`.

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Observations
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; - Students dynamically choose locations or exit based on conditions.
;; - Crowd and noise indicators update in real-time.
;; - Train noise adds external variability.

;; Use this simulation to explore campus dynamics and visualize decision-making processes!