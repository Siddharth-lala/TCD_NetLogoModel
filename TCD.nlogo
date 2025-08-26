turtles-own [
  location-name ;; Name used to distinguish locations
  time-train ;; Timer for controlling the red color duration
  capacity ;; Maximum capacity of the location
  current-occupancy ;; Current number of occupants
  target-location ;; Target location for students
  duration-time ;; Timer for students' stay duration
]

to setup
  clear-all
  reset-ticks

  import-drawing "tcd-campus-map.jpg"

  ;; Create basic properties of locations, including name and position
  let locations [
    ["Berkeley Library" -9.5 -8 300]
    ["Hamilton Library" 38 7 200]
    ["1937 Reading Room" -26.5 -9.5 80]
    ["Arts Building" -18 -18 80]
    ["EE Building" -9 16.5 80]
    ["Regent House" -40.8 -7 50]
    ["Chemistry building" 26 -4.5 70]
    ["College Buildings" 12 19.5 200]
    ["Parson Building" 30 -15 50]
    ["The Buttery" -32 8 30]
    ["Ussher Library" -7 -16 300]
    ["Bar & Cafe" 21.7 -9 30]
  ]



;; Iterate over locations to create markers, noise indicators, and crowd indicators
  foreach locations [
    [location]
    -> let name item 0 location
       let x item 1 location
       let y item 2 location
       let cap item 3 location

       ;; Create location markers
       create-turtles 1 [
         setxy x y
         set shape "circle"
         set capacity cap ;; Set location capacity
         set current-occupancy 0 ;; Initialize current occupancy
         set size 1.5
         set color blue
         set label name
         set label-color black
         set location-name name
       ]

       ;; Create noise indicators (square)
       create-turtles 1 [
         setxy x (y + 2)
         set shape "square"
         set size 2
         set color lime ;; Default noise level: green
         set location-name name ;; Associate location name
         set time-train 0 ;; Initialize timer
       ]

       ;; Create crowd indicators (triangle)
       create-turtles 1 [
         setxy (x + 2) y
         set shape "triangle"
         set size 2
         set color lime ;; Default crowd level: green
         set location-name name
       ]
  ]
  ;; Create  students
  setup-students
end

to setup-students
  create-turtles 50 [
    set shape "person"
    set size 0.8
    set color black
    setxy random-xcor random-ycor ;; Initialize at a random position on the map
    set target-location nobody ;; No initial target
  ]
end

to generate-new-students

  let entrances [
    ["Science Gallery" 22 24]
    ["Bb Entrance" 10 24]
    ["Front Gate" -45 0]
    ["Printing House entrance" -15 24]
    ["Nassau Street" -30 -24]
    ["Car Entrance" 30 -24]

    ]
  ;; Create 10 new students at random positions along the edge of the map
  let students 10
  if bad-weather? = true[
    set students 1 ;; Fewer students arrive when the weather is bad
  ]


      ;; Create the students
  create-turtles students [
    set shape "person"
    set size 0.8
    set color black
    set target-location nobody

    ;; Randomly select an entrance from the list
    let chosen-entrance one-of entrances
    let entrance-x item 1 chosen-entrance
    let entrance-y item 2 chosen-entrance

    ;; Set the student's position to the coordinates of the chosen entrance
    setxy entrance-x entrance-y
  ]

end

to move-students

 let exits [
    ["Science Gallery" 22 24]
    ["Bb Entrance" 10 24]
    ["Front Gate" -45 0]
    ["Printing House entrance" -10 24]
    ["Nassau Street" -22 -24]
    ["Car Entrance" 30 -24]

    ]

  ask turtles with [shape = "person" and color != gray] [
    if target-location = nobody [
      ;; 80% chance of choosing a location to study
      ;if random 100 < 80 [
        let potential-target one-of turtles with [shape = "circle" and current-occupancy < capacity]
        if potential-target != nobody [
          set target-location potential-target
        ]
      ;]
      ;; 20% chance of leaving the campus
      if random 100 < 20 [
        set target-location "exit"

      ]
    ]

    if target-location != nobody [
      ;; Move towards the target location
      if target-location = "exit" [
        ;; Move towards the edge of the map
        let selected-exit one-of exits
        let exit-x item 1 selected-exit
        let exit-y item 2 selected-exit
        facexy exit-x exit-y
        fd 1
        if abs pxcor = max-pxcor or abs pycor = max-pycor [
          die ;; Student leaves the map
        ]

      ]
      if target-location != "exit" [
        face target-location
        fd 0.5

        ;; Check if the student has reached the target location
        if distance target-location < 1 [
          ask target-location [
            if current-occupancy < capacity [
              ;; Increment the current occupancy at the target location
              set current-occupancy current-occupancy + 1
              ask myself [
                ;; Mark the student as arrived
                set color gray
                set target-location nobody
                ;; Set a random stay duration (extended time range)
                set duration-time random 250 + 50 ;; Stay for 50-150 ticks
              ]
            ]
          ]
        ]
      ]
    ]
  ]
end




to leave-locations
  ask turtles with [shape = "person" and color = gray] [
    ;; Decrease the stay timer
    if duration-time > 0 [
      set duration-time duration-time - 1
    ]

    ;; When the stay timer reaches zero, handle leaving the location
    if duration-time <= 0 [
      let current-location one-of turtles with [shape = "circle" and distance myself < 1]
      if current-location != nobody [
        ask current-location [
          ;; Decrease the current occupancy at this location
          set current-occupancy current-occupancy - 1
        ]
      ]
      ;; Change the student color back to black
      set color black
      ;; Reset the target location to allow the student to find a new one
      set target-location nobody

  ]
  ]
end




to reassign-based-on-noise
  ask turtles with [shape = "person" and color = gray] [
    ;; Only 10% of the students will consider moving due to noise
    if random 100 < 5 [
      let current-location one-of turtles with [shape = "circle" and distance myself < 1]
      if current-location != nobody [
        ;; Check the noise indicator's color for the current location
        let noise-indicator one-of turtles with [shape = "square" and location-name = [location-name] of current-location]
        if noise-indicator != nobody [
          ;; If the noise is red, look for a yellow or green location
          if [color] of noise-indicator = red [
            let quieter-location one-of turtles with [
              shape = "circle" and location-name != [location-name] of current-location and
              any? turtles with [shape = "square" and location-name = [location-name] of myself and color != red]
            ]
            if quieter-location != nobody [
              ;; Leave current location and move to a quieter location
              ask current-location [
                set current-occupancy current-occupancy - 1
              ]
              set color black
              set target-location quieter-location
            ]
          ]
          ;; If the noise is yellow, look for a green location
          if [color] of noise-indicator = yellow [
            let quieter-location one-of turtles with [
              shape = "circle" and location-name != [location-name] of current-location and
              any? turtles with [shape = "square" and location-name = [location-name] of myself and color = green]
            ]
            if quieter-location != nobody [
              ;; Leave current location and move to a greener location
              ask current-location [
                set current-occupancy current-occupancy - 1
              ]
              set color black
              set target-location quieter-location
            ]
          ]
        ]
      ]
    ]
  ]
end



to update-occupancy
  ;; Reset the current occupancy for each location
  ask turtles with [shape = "circle"] [
    set current-occupancy 0
  ]

  ;; Recalculate the number of students at each location
  ask turtles with [shape = "person" and color = gray] [
    let related-location one-of turtles with [shape = "circle" and distance myself < 1]
    if related-location != nobody [
      ask related-location [
        set current-occupancy current-occupancy + 1
      ]
    ]
  ]
end

to update-crowd-indicators
  ask turtles with [shape = "triangle"] [
    let related-location one-of turtles with [shape = "circle" and location-name = [location-name] of myself]
    if related-location != nobody [
      let occupancy ([current-occupancy] of related-location)
      let location-capacity ([capacity] of related-location)

      if location-capacity > 0 [
        let occupancy-rate (occupancy / location-capacity)

        if occupancy-rate < 0.4 [
          set color lime ;; Below 40% - Green
        ]
        if occupancy-rate >= 0.4 and occupancy-rate < 0.8 [
          set color yellow ;; 40%-80% - Yellow
        ]
        if occupancy-rate >= 0.8 and occupancy-rate < 1 [
          set color red ;; 80%-100% - Red
        ]
        if occupancy-rate >= 1 [
          set color gray ;; 100% - Full
        ]
      ]
    ]
  ]
end

to update-noise-indicators
  ask turtles with [shape = "square"] [
    ;; Check if train noise is active
    if time-train > 0 [
      ;; If train noise is active, keep it red
      set color red
    ]
    ;; If no train noise, calculate normal noise levels
    if time-train <= 0 [
      let related-location one-of turtles with [shape = "circle" and location-name = [location-name] of myself]
      if related-location != nobody [
        let occupancy ([current-occupancy] of related-location)
        let location-capacity ([capacity] of related-location)

        if location-capacity > 0 [
          let noise-rate (occupancy / location-capacity)

          if noise-rate < 0.3 [
            set color lime ;; Below 30% - Green
          ]
          if noise-rate >= 0.3 and noise-rate < 0.7 [
            set color yellow ;; 30%-70% - Yellow
          ]
          if noise-rate >= 0.7 [
            set color red ;; Above 70% - Red
          ]
        ]
      ]
    ]
  ]
end

to simulate-train-noise
  ;; Trigger noise changes every 30 ticks
  if ticks mod 30 = 0 [
    ask turtles with [shape = "square" and (location-name = "Hamilton Library" or location-name = "College Buildings")] [
      ;; Temporarily increase noise
      set color red
      set time-train 3
    ]
  ]

  ;; Restore normal noise levels
  ask turtles with [shape = "square" and time-train > 0] [
    set time-train time-train - 1
    if time-train <= 0 [
      let related-location one-of turtles with [shape = "circle" and location-name = [location-name] of myself]
      if related-location != nobody [
        let occupancy ([current-occupancy] of related-location)
        let location-capacity ([capacity] of related-location)
        if location-capacity > 0 [
          let noise-rate (occupancy / location-capacity)
          if noise-rate < 0.3 [
            set color lime ;; Below 30% - Green
          ]
          if noise-rate >= 0.3 and noise-rate < 0.7 [
            set color yellow ;; 30%-70% - Yellow
          ]
          if noise-rate >= 0.7 and noise-rate < 1 [
            set color red ;; Above 70% - Red
          ]
        ]
      ]
    ]
  ]
end

to go
  generate-new-students ;; Generate new students every tick
   move-students ;; Move students to their target locations
  leave-locations ;; Handle students leaving locations
  simulate-train-noise ;; Simulate train noise
  update-occupancy ;; Update the occupancy data for each location
  update-crowd-indicators ;; Update the crowd indicator colors
  update-noise-indicators ;; Update the noise indicator colors
  reassign-based-on-noise ;; Reassign students based on noise levels
  tick
end
@#$#@#$#@
GRAPHICS-WINDOW
210
10
1401
656
-1
-1
13.0
1
10
1
1
1
0
0
0
1
-45
45
-24
24
1
1
1
ticks
30.0

BUTTON
27
21
148
54
Mark location
setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
31
86
187
119
Students behaviour
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

SWITCH
71
151
212
184
bad-weather?
bad-weather?
1
1
-1000

@#$#@#$#@
## WHAT IS IT?

(a general understanding of what the model is trying to show or explain)

## HOW IT WORKS

(what rules the agents use to create the overall behavior of the model)

## HOW TO USE IT

(how to use the model, including a description of each of the items in the Interface tab)

## THINGS TO NOTICE

(suggested things for the user to notice while running the model)

## THINGS TO TRY

(suggested things for the user to try to do (move sliders, switches, etc.) with the model)

## EXTENDING THE MODEL

(suggested things to add or change in the Code tab to make the model more complicated, detailed, accurate, etc.)

## NETLOGO FEATURES

(interesting or unusual features of NetLogo that the model uses, particularly in the Code tab; or where workarounds were needed for missing features)

## RELATED MODELS

(models in the NetLogo Models Library and elsewhere which are of related interest)

## CREDITS AND REFERENCES

(a reference to the model's URL on the web if it has one, as well as any other necessary credits, citations, and links)
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

airplane
true
0
Polygon -7500403 true true 150 0 135 15 120 60 120 105 15 165 15 195 120 180 135 240 105 270 120 285 150 270 180 285 210 270 165 240 180 180 285 195 285 165 180 105 180 60 165 15

arrow
true
0
Polygon -7500403 true true 150 0 0 150 105 150 105 293 195 293 195 150 300 150

box
false
0
Polygon -7500403 true true 150 285 285 225 285 75 150 135
Polygon -7500403 true true 150 135 15 75 150 15 285 75
Polygon -7500403 true true 15 75 15 225 150 285 150 135
Line -16777216 false 150 285 150 135
Line -16777216 false 150 135 15 75
Line -16777216 false 150 135 285 75

bug
true
0
Circle -7500403 true true 96 182 108
Circle -7500403 true true 110 127 80
Circle -7500403 true true 110 75 80
Line -7500403 true 150 100 80 30
Line -7500403 true 150 100 220 30

butterfly
true
0
Polygon -7500403 true true 150 165 209 199 225 225 225 255 195 270 165 255 150 240
Polygon -7500403 true true 150 165 89 198 75 225 75 255 105 270 135 255 150 240
Polygon -7500403 true true 139 148 100 105 55 90 25 90 10 105 10 135 25 180 40 195 85 194 139 163
Polygon -7500403 true true 162 150 200 105 245 90 275 90 290 105 290 135 275 180 260 195 215 195 162 165
Polygon -16777216 true false 150 255 135 225 120 150 135 120 150 105 165 120 180 150 165 225
Circle -16777216 true false 135 90 30
Line -16777216 false 150 105 195 60
Line -16777216 false 150 105 105 60

car
false
0
Polygon -7500403 true true 300 180 279 164 261 144 240 135 226 132 213 106 203 84 185 63 159 50 135 50 75 60 0 150 0 165 0 225 300 225 300 180
Circle -16777216 true false 180 180 90
Circle -16777216 true false 30 180 90
Polygon -16777216 true false 162 80 132 78 134 135 209 135 194 105 189 96 180 89
Circle -7500403 true true 47 195 58
Circle -7500403 true true 195 195 58

circle
false
0
Circle -7500403 true true 0 0 300

circle 2
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240

cow
false
0
Polygon -7500403 true true 200 193 197 249 179 249 177 196 166 187 140 189 93 191 78 179 72 211 49 209 48 181 37 149 25 120 25 89 45 72 103 84 179 75 198 76 252 64 272 81 293 103 285 121 255 121 242 118 224 167
Polygon -7500403 true true 73 210 86 251 62 249 48 208
Polygon -7500403 true true 25 114 16 195 9 204 23 213 25 200 39 123

cylinder
false
0
Circle -7500403 true true 0 0 300

dot
false
0
Circle -7500403 true true 90 90 120

face happy
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 255 90 239 62 213 47 191 67 179 90 203 109 218 150 225 192 218 210 203 227 181 251 194 236 217 212 240

face neutral
false
0
Circle -7500403 true true 8 7 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Rectangle -16777216 true false 60 195 240 225

face sad
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 168 90 184 62 210 47 232 67 244 90 220 109 205 150 198 192 205 210 220 227 242 251 229 236 206 212 183

fish
false
0
Polygon -1 true false 44 131 21 87 15 86 0 120 15 150 0 180 13 214 20 212 45 166
Polygon -1 true false 135 195 119 235 95 218 76 210 46 204 60 165
Polygon -1 true false 75 45 83 77 71 103 86 114 166 78 135 60
Polygon -7500403 true true 30 136 151 77 226 81 280 119 292 146 292 160 287 170 270 195 195 210 151 212 30 166
Circle -16777216 true false 215 106 30

flag
false
0
Rectangle -7500403 true true 60 15 75 300
Polygon -7500403 true true 90 150 270 90 90 30
Line -7500403 true 75 135 90 135
Line -7500403 true 75 45 90 45

flower
false
0
Polygon -10899396 true false 135 120 165 165 180 210 180 240 150 300 165 300 195 240 195 195 165 135
Circle -7500403 true true 85 132 38
Circle -7500403 true true 130 147 38
Circle -7500403 true true 192 85 38
Circle -7500403 true true 85 40 38
Circle -7500403 true true 177 40 38
Circle -7500403 true true 177 132 38
Circle -7500403 true true 70 85 38
Circle -7500403 true true 130 25 38
Circle -7500403 true true 96 51 108
Circle -16777216 true false 113 68 74
Polygon -10899396 true false 189 233 219 188 249 173 279 188 234 218
Polygon -10899396 true false 180 255 150 210 105 210 75 240 135 240

house
false
0
Rectangle -7500403 true true 45 120 255 285
Rectangle -16777216 true false 120 210 180 285
Polygon -7500403 true true 15 120 150 15 285 120
Line -16777216 false 30 120 270 120

leaf
false
0
Polygon -7500403 true true 150 210 135 195 120 210 60 210 30 195 60 180 60 165 15 135 30 120 15 105 40 104 45 90 60 90 90 105 105 120 120 120 105 60 120 60 135 30 150 15 165 30 180 60 195 60 180 120 195 120 210 105 240 90 255 90 263 104 285 105 270 120 285 135 240 165 240 180 270 195 240 210 180 210 165 195
Polygon -7500403 true true 135 195 135 240 120 255 105 255 105 285 135 285 165 240 165 195

line
true
0
Line -7500403 true 150 0 150 300

line half
true
0
Line -7500403 true 150 0 150 150

pentagon
false
0
Polygon -7500403 true true 150 15 15 120 60 285 240 285 285 120

person
false
0
Circle -7500403 true true 110 5 80
Polygon -7500403 true true 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105

plant
false
0
Rectangle -7500403 true true 135 90 165 300
Polygon -7500403 true true 135 255 90 210 45 195 75 255 135 285
Polygon -7500403 true true 165 255 210 210 255 195 225 255 165 285
Polygon -7500403 true true 135 180 90 135 45 120 75 180 135 210
Polygon -7500403 true true 165 180 165 210 225 180 255 120 210 135
Polygon -7500403 true true 135 105 90 60 45 45 75 105 135 135
Polygon -7500403 true true 165 105 165 135 225 105 255 45 210 60
Polygon -7500403 true true 135 90 120 45 150 15 180 45 165 90

sheep
false
15
Circle -1 true true 203 65 88
Circle -1 true true 70 65 162
Circle -1 true true 150 105 120
Polygon -7500403 true false 218 120 240 165 255 165 278 120
Circle -7500403 true false 214 72 67
Rectangle -1 true true 164 223 179 298
Polygon -1 true true 45 285 30 285 30 240 15 195 45 210
Circle -1 true true 3 83 150
Rectangle -1 true true 65 221 80 296
Polygon -1 true true 195 285 210 285 210 240 240 210 195 210
Polygon -7500403 true false 276 85 285 105 302 99 294 83
Polygon -7500403 true false 219 85 210 105 193 99 201 83

square
false
0
Rectangle -7500403 true true 30 30 270 270

square 2
false
0
Rectangle -7500403 true true 30 30 270 270
Rectangle -16777216 true false 60 60 240 240

star
false
0
Polygon -7500403 true true 151 1 185 108 298 108 207 175 242 282 151 216 59 282 94 175 3 108 116 108

target
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240
Circle -7500403 true true 60 60 180
Circle -16777216 true false 90 90 120
Circle -7500403 true true 120 120 60

tree
false
0
Circle -7500403 true true 118 3 94
Rectangle -6459832 true false 120 195 180 300
Circle -7500403 true true 65 21 108
Circle -7500403 true true 116 41 127
Circle -7500403 true true 45 90 120
Circle -7500403 true true 104 74 152

triangle
false
0
Polygon -7500403 true true 150 30 15 255 285 255

triangle 2
false
0
Polygon -7500403 true true 150 30 15 255 285 255
Polygon -16777216 true false 151 99 225 223 75 224

truck
false
0
Rectangle -7500403 true true 4 45 195 187
Polygon -7500403 true true 296 193 296 150 259 134 244 104 208 104 207 194
Rectangle -1 true false 195 60 195 105
Polygon -16777216 true false 238 112 252 141 219 141 218 112
Circle -16777216 true false 234 174 42
Rectangle -7500403 true true 181 185 214 194
Circle -16777216 true false 144 174 42
Circle -16777216 true false 24 174 42
Circle -7500403 false true 24 174 42
Circle -7500403 false true 144 174 42
Circle -7500403 false true 234 174 42

turtle
true
0
Polygon -10899396 true false 215 204 240 233 246 254 228 266 215 252 193 210
Polygon -10899396 true false 195 90 225 75 245 75 260 89 269 108 261 124 240 105 225 105 210 105
Polygon -10899396 true false 105 90 75 75 55 75 40 89 31 108 39 124 60 105 75 105 90 105
Polygon -10899396 true false 132 85 134 64 107 51 108 17 150 2 192 18 192 52 169 65 172 87
Polygon -10899396 true false 85 204 60 233 54 254 72 266 85 252 107 210
Polygon -7500403 true true 119 75 179 75 209 101 224 135 220 225 175 261 128 261 81 224 74 135 88 99

wheel
false
0
Circle -7500403 true true 3 3 294
Circle -16777216 true false 30 30 240
Line -7500403 true 150 285 150 15
Line -7500403 true 15 150 285 150
Circle -7500403 true true 120 120 60
Line -7500403 true 216 40 79 269
Line -7500403 true 40 84 269 221
Line -7500403 true 40 216 269 79
Line -7500403 true 84 40 221 269

wolf
false
0
Polygon -16777216 true false 253 133 245 131 245 133
Polygon -7500403 true true 2 194 13 197 30 191 38 193 38 205 20 226 20 257 27 265 38 266 40 260 31 253 31 230 60 206 68 198 75 209 66 228 65 243 82 261 84 268 100 267 103 261 77 239 79 231 100 207 98 196 119 201 143 202 160 195 166 210 172 213 173 238 167 251 160 248 154 265 169 264 178 247 186 240 198 260 200 271 217 271 219 262 207 258 195 230 192 198 210 184 227 164 242 144 259 145 284 151 277 141 293 140 299 134 297 127 273 119 270 105
Polygon -7500403 true true -1 195 14 180 36 166 40 153 53 140 82 131 134 133 159 126 188 115 227 108 236 102 238 98 268 86 269 92 281 87 269 103 269 113

x
false
0
Polygon -7500403 true true 270 75 225 30 30 225 75 270
Polygon -7500403 true true 30 75 75 30 270 225 225 270
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
