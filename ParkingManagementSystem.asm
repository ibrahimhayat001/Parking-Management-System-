; VEHICLE PARKING SYSTEM - EMU8086 VERSION
; Updated with correct fees: Car=200, Rickshaw=150, Bus=250

.MODEL SMALL
.STACK 100H

.DATA
    ; Menu
    MENU DB 13,10,'=== VEHICLE PARKING SYSTEM ===',13,10
         DB '1. Park a Car',13,10
         DB '2. Park a Bus',13,10
         DB '3. Park a Rickshaw',13,10
         DB '4. Show All Vehicles',13,10
         DB '5. Remove a Vehicle',13,10
         DB '6. Show Total Revenue',13,10
         DB '7. Exit',13,10,13,10
         DB 'Enter your choice (1-7): $'
    
    ; Vehicle prices
    CAR_PRICE DW 200
    BUS_PRICE DW 250
    RICK_PRICE DW 150
    
    ; Fee messages
    CAR_FEE_MSG DB 13,10,'Car parking fee: $'
    BUS_FEE_MSG DB 13,10,'Bus parking fee: $'
    RICK_FEE_MSG DB 13,10,'Rickshaw parking fee: $'
    DOLLAR_SIGN DB '$',13,10,'$'
    
    ; Prompts
    PLATE_PROMPT DB 13,10,'Enter vehicle number plate (max 6 chars): $'
    TYPE_PROMPT DB 13,10,'Select vehicle type to remove:',13,10
                DB '1. Car',13,10
                DB '2. Bus',13,10
                DB '3. Rickshaw',13,10
                DB 'Enter choice: $'
    REMOVE_PLATE DB 13,10,'Enter number plate to remove: $'
    
    ; Display headers
    HEADER DB 13,10,'SN',9,'Number Plate',9,'Type',13,10,'$'
    SEPARATOR DB '-----------------------------',13,10,'$'
    DBL_NEWLINE DB 13,10,13,10,'$'
    NEWLINE DB 13,10,'$'
    
    ; Count messages
    TOTAL_CARS_MSG DB 13,10,'Total Cars: $'
    TOTAL_BUSES_MSG DB 13,10,'Total Buses: $'
    TOTAL_RICKS_MSG DB 13,10,'Total Rickshaws: $'
    TOTAL_VEHICLES_MSG DB 13,10,'Total Vehicles: $'
    TOTAL_REVENUE_MSG DB 13,10,'Total Revenue: $'
    
    ; Status messages
    PARKED_MSG DB 13,10,'Vehicle parked successfully!',13,10,13,10,'$'
    REMOVED_MSG DB 13,10,'Vehicle removed successfully!',13,10,13,10,'$'
    NOT_FOUND_MSG DB 13,10,'Vehicle not found!',13,10,13,10,'$'
    EMPTY_MSG DB 13,10,'No vehicles parked.',13,10,13,10,'$'
    FULL_MSG DB 13,10,'Parking is full for this vehicle type!',13,10,13,10,'$'
    INVALID_CHOICE DB 13,10,'Invalid choice! Try again.',13,10,13,10,'$'
    
    ; Counters
    CAR_COUNT DW 0
    BUS_COUNT DW 0
    RICK_COUNT DW 0
    TOTAL_VEHICLES DW 0
    TOTAL_REVENUE DW 0
    
    ; Constants
    MAX_VEHICLES EQU 5
    PLATE_LENGTH EQU 7  ; 6 chars + null terminator
    
    ; Vehicle storage arrays
    CAR_PLATES DB MAX_VEHICLES * PLATE_LENGTH DUP('$')
    BUS_PLATES DB MAX_VEHICLES * PLATE_LENGTH DUP('$')
    RICK_PLATES DB MAX_VEHICLES * PLATE_LENGTH DUP('$')
    
    ; Type identifiers
    CAR_TYPE DB 'CAR$'
    BUS_TYPE DB 'BUS$'
    RICK_TYPE DB 'RICKSHAW$'
    
    ; Input buffers
    CHOICE DB ?
    PLATE_INPUT DB PLATE_LENGTH, ?, PLATE_LENGTH DUP('$')
    NUM_BUFFER DB 6 DUP('$')
    TEMP_PLATE DB PLATE_LENGTH DUP('$')
    REMOVE_TYPE DB ?

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX
    MOV ES, AX
    
MAIN_LOOP:
    CALL DISPLAY_MENU
    CALL GET_CHOICE
    
    CMP AL, '1'
    JE PARK_CAR
    CMP AL, '2'
    JE PARK_BUS
    CMP AL, '3'
    JE PARK_RICKSHAW
    CMP AL, '4'
    JE SHOW_ALL_VEHICLES
    CMP AL, '5'
    JE REMOVE_VEHICLE
    CMP AL, '6'
    JE SHOW_REVENUE
    CMP AL, '7'
    JE EXIT_PROGRAM
    
    ; Invalid choice
    LEA DX, INVALID_CHOICE
    MOV AH, 09H
    INT 21H
    JMP MAIN_LOOP

PARK_CAR:
    CALL PARK_CAR_PROC
    JMP MAIN_LOOP

PARK_BUS:
    CALL PARK_BUS_PROC
    JMP MAIN_LOOP

PARK_RICKSHAW:
    CALL PARK_RICKSHAW_PROC
    JMP MAIN_LOOP

SHOW_ALL_VEHICLES:
    CALL SHOW_ALL
    JMP MAIN_LOOP

REMOVE_VEHICLE:
    CALL REMOVE_VEHICLE_PROC
    JMP MAIN_LOOP

SHOW_REVENUE:
    CALL SHOW_REVENUE_PROC
    JMP MAIN_LOOP

EXIT_PROGRAM:
    MOV AH, 4CH
    INT 21H
MAIN ENDP

; ========== DISPLAY MENU ==========
DISPLAY_MENU PROC
    LEA DX, MENU
    MOV AH, 09H
    INT 21H
    RET
DISPLAY_MENU ENDP

; ========== GET USER CHOICE ==========
GET_CHOICE PROC
    MOV AH, 01H
    INT 21H
    MOV CHOICE, AL
    RET
GET_CHOICE ENDP

; ========== GET PLATE NUMBER ==========
GET_PLATE_NUMBER PROC
    ; Display prompt on NEW LINE
    LEA DX, PLATE_PROMPT
    MOV AH, 09H
    INT 21H
    
    ; Clear the input buffer first
    MOV CX, PLATE_LENGTH
    LEA DI, PLATE_INPUT + 2
    MOV AL, '$'
    REP STOSB
    
    ; Get plate input
    LEA DX, PLATE_INPUT
    MOV AH, 0AH
    INT 21H
    
    ; Replace carriage return with '$'
    LEA SI, PLATE_INPUT + 1
    MOV CL, [SI]
    MOV CH, 0
    CMP CX, 0
    JE NO_INPUT
    
    INC SI
    ADD SI, CX
    MOV BYTE PTR [SI], '$'
    
NO_INPUT:
    ; Add newline for better formatting
    LEA DX, NEWLINE
    MOV AH, 09H
    INT 21H
    
    RET
GET_PLATE_NUMBER ENDP

; ========== PARK CAR ==========
PARK_CAR_PROC PROC
    ; Display car fee message
    LEA DX, CAR_FEE_MSG
    MOV AH, 09H
    INT 21H
    
    ; Display the actual fee amount (200)
    MOV AX, CAR_PRICE
    CALL DISPLAY_NUMBER
    
    ; Display dollar sign
    LEA DX, DOLLAR_SIGN
    MOV AH, 09H
    INT 21H
    
    CALL GET_PLATE_NUMBER
    CALL ADD_CAR
    RET
PARK_CAR_PROC ENDP

; ========== PARK BUS ==========
PARK_BUS_PROC PROC
    ; Display bus fee message
    LEA DX, BUS_FEE_MSG
    MOV AH, 09H
    INT 21H
    
    ; Display the actual fee amount (250)
    MOV AX, BUS_PRICE
    CALL DISPLAY_NUMBER
    
    ; Display dollar sign
    LEA DX, DOLLAR_SIGN
    MOV AH, 09H
    INT 21H
    
    CALL GET_PLATE_NUMBER
    CALL ADD_BUS
    RET
PARK_BUS_PROC ENDP

; ========== PARK RICKSHAW ==========
PARK_RICKSHAW_PROC PROC
    ; Display rickshaw fee message
    LEA DX, RICK_FEE_MSG
    MOV AH, 09H
    INT 21H
    
    ; Display the actual fee amount (150)
    MOV AX, RICK_PRICE
    CALL DISPLAY_NUMBER
    
    ; Display dollar sign
    LEA DX, DOLLAR_SIGN
    MOV AH, 09H
    INT 21H
    
    CALL GET_PLATE_NUMBER
    CALL ADD_RICKSHAW
    RET
PARK_RICKSHAW_PROC ENDP

; ========== ADD CAR ==========
ADD_CAR PROC
    ; Check if parking is full
    MOV AX, CAR_COUNT
    CMP AX, MAX_VEHICLES
    JL NOT_FULL_CAR
    
    ; Parking full
    LEA DX, FULL_MSG
    MOV AH, 09H
    INT 21H
    RET
    
NOT_FULL_CAR:
    ; Check if plate was entered
    LEA SI, PLATE_INPUT + 2
    CMP BYTE PTR [SI], '$'
    JE NO_PLATE_ENTERED
    
    ; Calculate position in array
    MOV AX, CAR_COUNT
    MOV BX, PLATE_LENGTH
    MUL BX
    LEA DI, CAR_PLATES
    ADD DI, AX
    
    ; Copy plate number
    LEA SI, PLATE_INPUT + 2
    MOV CX, PLATE_LENGTH - 1
    
COPY_CAR_PLATE_LOOP:
    MOV AL, [SI]
    CMP AL, 13      ; Check for carriage return
    JE END_COPY_CAR
    CMP AL, '$'     ; Check for end of string
    JE END_COPY_CAR
    MOV [DI], AL
    INC SI
    INC DI
    LOOP COPY_CAR_PLATE_LOOP
    
END_COPY_CAR:
    ; Null terminate
    MOV BYTE PTR [DI], '$'
    
    ; Update counters
    INC CAR_COUNT
    INC TOTAL_VEHICLES
    
    ; Add to revenue (FEE IS PAID - DON'T SUBTRACT LATER!)
    MOV AX, CAR_PRICE
    ADD TOTAL_REVENUE, AX
    
    ; Success message
    LEA DX, PARKED_MSG
    MOV AH, 09H
    INT 21H
    
    RET
    
NO_PLATE_ENTERED:
    LEA DX, NEWLINE
    MOV AH, 09H
    INT 21H
    RET
ADD_CAR ENDP

; ========== ADD BUS ==========
ADD_BUS PROC
    MOV AX, BUS_COUNT
    CMP AX, MAX_VEHICLES
    JL NOT_FULL_BUS
    
    LEA DX, FULL_MSG
    MOV AH, 09H
    INT 21H
    RET
    
NOT_FULL_BUS:
    ; Check if plate was entered
    LEA SI, PLATE_INPUT + 2
    CMP BYTE PTR [SI], '$'
    JE NO_PLATE_ENTERED_BUS
    
    MOV AX, BUS_COUNT
    MOV BX, PLATE_LENGTH
    MUL BX
    LEA DI, BUS_PLATES
    ADD DI, AX
    
    LEA SI, PLATE_INPUT + 2
    MOV CX, PLATE_LENGTH - 1
    
COPY_BUS_PLATE_LOOP:
    MOV AL, [SI]
    CMP AL, 13
    JE END_COPY_BUS
    CMP AL, '$'
    JE END_COPY_BUS
    MOV [DI], AL
    INC SI
    INC DI
    LOOP COPY_BUS_PLATE_LOOP
    
END_COPY_BUS:
    MOV BYTE PTR [DI], '$'
    
    INC BUS_COUNT
    INC TOTAL_VEHICLES
    
    MOV AX, BUS_PRICE
    ADD TOTAL_REVENUE, AX
    
    LEA DX, PARKED_MSG
    MOV AH, 09H
    INT 21H
    
    RET
    
NO_PLATE_ENTERED_BUS:
    LEA DX, NEWLINE
    MOV AH, 09H
    INT 21H
    RET
ADD_BUS ENDP

; ========== ADD RICKSHAW ==========
ADD_RICKSHAW PROC
    MOV AX, RICK_COUNT
    CMP AX, MAX_VEHICLES
    JL NOT_FULL_RICK
    
    LEA DX, FULL_MSG
    MOV AH, 09H
    INT 21H
    RET
    
NOT_FULL_RICK:
    ; Check if plate was entered
    LEA SI, PLATE_INPUT + 2
    CMP BYTE PTR [SI], '$'
    JE NO_PLATE_ENTERED_RICK
    
    MOV AX, RICK_COUNT
    MOV BX, PLATE_LENGTH
    MUL BX
    LEA DI, RICK_PLATES
    ADD DI, AX
    
    LEA SI, PLATE_INPUT + 2
    MOV CX, PLATE_LENGTH - 1
    
COPY_RICK_PLATE_LOOP:
    MOV AL, [SI]
    CMP AL, 13
    JE END_COPY_RICK
    CMP AL, '$'
    JE END_COPY_RICK
    MOV [DI], AL
    INC SI
    INC DI
    LOOP COPY_RICK_PLATE_LOOP
    
END_COPY_RICK:
    MOV BYTE PTR [DI], '$'
    
    INC RICK_COUNT
    INC TOTAL_VEHICLES
    
    MOV AX, RICK_PRICE
    ADD TOTAL_REVENUE, AX
    
    LEA DX, PARKED_MSG
    MOV AH, 09H
    INT 21H
    
    RET
    
NO_PLATE_ENTERED_RICK:
    LEA DX, NEWLINE
    MOV AH, 09H
    INT 21H
    RET
ADD_RICKSHAW ENDP

; ========== SHOW ALL VEHICLES ==========
SHOW_ALL PROC
    ; Check if any vehicles
    MOV AX, TOTAL_VEHICLES
    CMP AX, 0
    JNZ HAS_VEHICLES
    
    ; No vehicles
    LEA DX, EMPTY_MSG
    MOV AH, 09H
    INT 21H
    JMP SHOW_ALL_END
    
HAS_VEHICLES:
    ; Display header
    LEA DX, SEPARATOR
    MOV AH, 09H
    INT 21H
    
    LEA DX, HEADER
    MOV AH, 09H
    INT 21H
    
    LEA DX, SEPARATOR
    MOV AH, 09H
    INT 21H
    
    ; Display Cars
    MOV CX, CAR_COUNT
    CMP CX, 0
    JE SHOW_BUSES
    
    MOV BX, 0  ; Serial number counter
    LEA SI, CAR_PLATES
    
DISPLAY_CARS_LOOP:
    INC BX  ; Increment serial number (starts from 1)
    
    ; Display serial number
    PUSH BX
    PUSH CX      ;Push Use Like Stack LIFO Method
    PUSH SI
    
    MOV AX, BX
    CALL DISPLAY_NUMBER
    
    ; Tab
    MOV AH, 02H
    MOV DL, 9
    INT 21H
    INT 21H  ; Second tab for alignment
    
    ; Display plate number
    POP SI       ;Source Index
    PUSH SI
    MOV DX, SI
    MOV AH, 09H
    INT 21H
    
    ; Tab
    MOV AH, 02H
    MOV DL, 9
    INT 21H
    
    ; Display type
    LEA DX, CAR_TYPE
    MOV AH, 09H
    INT 21H
    
    ; New line
    LEA DX, NEWLINE
    MOV AH, 09H
    INT 21H
    
    POP SI
    POP CX
    POP BX
    
    ; Next car
    ADD SI, PLATE_LENGTH
    LOOP DISPLAY_CARS_LOOP

SHOW_BUSES:
    ; Display Buses
    MOV CX, BUS_COUNT
    CMP CX, 0
    JE SHOW_RICKS
    
    LEA SI, BUS_PLATES
    
DISPLAY_BUSES_LOOP:
    INC BX
    
    PUSH BX
    PUSH CX
    PUSH SI
    
    MOV AX, BX
    CALL DISPLAY_NUMBER
    
    MOV AH, 02H
    MOV DL, 9
    INT 21H
    INT 21H
    
    POP SI
    PUSH SI
    MOV DX, SI
    MOV AH, 09H
    INT 21H
    
    MOV AH, 02H
    MOV DL, 9
    INT 21H
    LEA DX, BUS_TYPE
    MOV AH, 09H
    INT 21H
    
    LEA DX, NEWLINE
    MOV AH, 09H
    INT 21H
    
    POP SI
    POP CX
    POP BX
    
    ADD SI, PLATE_LENGTH
    LOOP DISPLAY_BUSES_LOOP

SHOW_RICKS:
    ; Display Rickshaws
    MOV CX, RICK_COUNT
    CMP CX, 0
    JE SHOW_TOTALS
    
    LEA SI, RICK_PLATES
    
DISPLAY_RICKS_LOOP:
    INC BX
    
    PUSH BX
    PUSH CX
    PUSH SI
    
    MOV AX, BX
    CALL DISPLAY_NUMBER
    
    MOV AH, 02H
    MOV DL, 9
    INT 21H
    INT 21H
    
    POP SI
    PUSH SI
    MOV DX, SI
    MOV AH, 09H
    INT 21H
    
    MOV AH, 02H
    MOV DL, 9
    INT 21H
    LEA DX, RICK_TYPE
    MOV AH, 09H
    INT 21H
    
    LEA DX, NEWLINE
    MOV AH, 09H
    INT 21H
    
    POP SI
    POP CX
    POP BX
    
    ADD SI, PLATE_LENGTH
    LOOP DISPLAY_RICKS_LOOP

SHOW_TOTALS:
    ; Show separator
    LEA DX, SEPARATOR
    MOV AH, 09H
    INT 21H
    
    ; Display counters
    CALL DISPLAY_COUNTERS

SHOW_ALL_END:
    ; Add space before returning to menu
    LEA DX, DBL_NEWLINE
    MOV AH, 09H
    INT 21H
    RET
SHOW_ALL ENDP

; ========== REMOVE VEHICLE ==========
REMOVE_VEHICLE_PROC PROC
    ; Ask for vehicle type
    LEA DX, TYPE_PROMPT
    MOV AH, 09H
    INT 21H
    
    ; Clear keyboard buffer before reading choice
    MOV AH, 0CH       ; Clear buffer
    MOV AL, 0         ; No input
    INT 21H
    
    ; Now get the choice
    MOV AH, 01H
    INT 21H
    MOV REMOVE_TYPE, AL
    
    ; Display newline
    LEA DX, NEWLINE
    MOV AH, 09H
    INT 21H
    
    ; Check the choice
    CMP REMOVE_TYPE, '1'
    JE REMOVE_CAR
    CMP REMOVE_TYPE, '2'
    JE REMOVE_BUS
    CMP REMOVE_TYPE, '3'
    JE REMOVE_RICK
    
    ; Invalid choice
    LEA DX, INVALID_CHOICE
    MOV AH, 09H
    INT 21H
    RET

REMOVE_CAR:
    MOV CX, CAR_COUNT
    CMP CX, 0
    JNE HAS_CARS_TO_REMOVE
    
    LEA DX, EMPTY_MSG
    MOV AH, 09H
    INT 21H
    RET
    
HAS_CARS_TO_REMOVE:
    ; Get plate to remove
    CALL GET_REMOVAL_PLATE
    
    ; Search for plate
    LEA SI, CAR_PLATES
    MOV CX, CAR_COUNT
    MOV DX, 0  ; Index
    
SEARCH_CAR_LOOP:
    PUSH CX
    PUSH SI
    PUSH DX
    
    ; Compare plates
    LEA DI, PLATE_INPUT + 2
    CALL COMPARE_STRINGS
    
    POP DX
    POP SI
    POP CX
    
    JE FOUND_CAR_TO_REMOVE
    
    INC DX
    ADD SI, PLATE_LENGTH
    LOOP SEARCH_CAR_LOOP
    
    ; Not found
    LEA DX, NOT_FOUND_MSG
    MOV AH, 09H
    INT 21H
    RET
    
FOUND_CAR_TO_REMOVE:
    ; Remove car (shift remaining cars)
    PUSH SI
    
    ; Calculate how many to shift
    MOV AX, CAR_COUNT
    DEC AX
    SUB AX, DX
    JZ NO_SHIFT_NEEDED_CAR
    
    ; Calculate bytes to move
    MOV CX, AX
    MOV AX, PLATE_LENGTH
    MUL CX
    
    MOV CX, AX
    POP SI
    PUSH SI
    
    MOV DI, SI
    ADD SI, PLATE_LENGTH
    CLD          ;Clear 
    REP MOVSB    ;MOVSB=INCREAMENT   REP = COPY
    
NO_SHIFT_NEEDED_CAR:
    POP SI
    
    ; Clear last entry      ;Last Parked Car
    MOV CX, PLATE_LENGTH
    MOV AL, '$'
    REP STOSB
    
    ; Update counters (BUT NOT REVENUE - FEE WAS ALREADY PAID!)
    DEC CAR_COUNT
    DEC TOTAL_VEHICLES
    ; DO NOT SUBTRACT FROM TOTAL_REVENUE HERE!
    
    ; Success message
    LEA DX, REMOVED_MSG
    MOV AH, 09H
    INT 21H
    
    RET

REMOVE_BUS:
    ; Similar to REMOVE_CAR but for buses
    MOV CX, BUS_COUNT
    CMP CX, 0
    JNE HAS_BUSES_TO_REMOVE
    
    LEA DX, EMPTY_MSG
    MOV AH, 09H
    INT 21H
    RET
    
HAS_BUSES_TO_REMOVE:
    CALL GET_REMOVAL_PLATE
    
    LEA SI, BUS_PLATES
    MOV CX, BUS_COUNT
    MOV DX, 0
    
SEARCH_BUS_LOOP:
    PUSH CX
    PUSH SI
    PUSH DX
    
    LEA DI, PLATE_INPUT + 2
    CALL COMPARE_STRINGS
    
    POP DX
    POP SI
    POP CX
    
    JE FOUND_BUS_TO_REMOVE
    
    INC DX
    ADD SI, PLATE_LENGTH
    LOOP SEARCH_BUS_LOOP
    
    LEA DX, NOT_FOUND_MSG
    MOV AH, 09H
    INT 21H
    RET
    
FOUND_BUS_TO_REMOVE:
    PUSH SI
    MOV AX, BUS_COUNT
    DEC AX
    SUB AX, DX
    JZ NO_SHIFT_NEEDED_BUS
    
    MOV CX, AX
    MOV AX, PLATE_LENGTH
    MUL CX
    
    MOV CX, AX
    POP SI
    PUSH SI
    
    MOV DI, SI
    ADD SI, PLATE_LENGTH
    CLD
    REP MOVSB
    
NO_SHIFT_NEEDED_BUS:
    POP SI
    
    MOV CX, PLATE_LENGTH
    MOV AL, '$'
    REP STOSB
    
    DEC BUS_COUNT
    DEC TOTAL_VEHICLES
    ; DO NOT SUBTRACT FROM TOTAL_REVENUE HERE!
    
    LEA DX, REMOVED_MSG
    MOV AH, 09H
    INT 21H
    
    RET

REMOVE_RICK:
    ; Similar to REMOVE_CAR but for rickshaws
    MOV CX, RICK_COUNT
    CMP CX, 0
    JNE HAS_RICKS_TO_REMOVE
    
    LEA DX, EMPTY_MSG
    MOV AH, 09H
    INT 21H
    RET
    
HAS_RICKS_TO_REMOVE:
    CALL GET_REMOVAL_PLATE
    
    LEA SI, RICK_PLATES
    MOV CX, RICK_COUNT
    MOV DX, 0
    
SEARCH_RICK_LOOP:
    PUSH CX
    PUSH SI
    PUSH DX
    
    LEA DI, PLATE_INPUT + 2
    CALL COMPARE_STRINGS
    
    POP DX
    POP SI
    POP CX
    
    JE FOUND_RICK_TO_REMOVE
    
    INC DX
    ADD SI, PLATE_LENGTH
    LOOP SEARCH_RICK_LOOP
    
    LEA DX, NOT_FOUND_MSG
    MOV AH, 09H
    INT 21H
    RET
    
FOUND_RICK_TO_REMOVE:
    PUSH SI
    MOV AX, RICK_COUNT
    DEC AX
    SUB AX, DX
    JZ NO_SHIFT_NEEDED_RICK
    
    MOV CX, AX
    MOV AX, PLATE_LENGTH
    MUL CX
    
    MOV CX, AX
    POP SI
    PUSH SI
    
    MOV DI, SI
    ADD SI, PLATE_LENGTH
    CLD
    REP MOVSB
    
NO_SHIFT_NEEDED_RICK:
    POP SI
    
    MOV CX, PLATE_LENGTH
    MOV AL, '$'
    REP STOSB
    
    DEC RICK_COUNT
    DEC TOTAL_VEHICLES
    ; DO NOT SUBTRACT FROM TOTAL_REVENUE HERE!
    
    LEA DX, REMOVED_MSG
    MOV AH, 09H
    INT 21H
    
    RET
REMOVE_VEHICLE_PROC ENDP

; ========== GET REMOVAL PLATE ==========
GET_REMOVAL_PLATE PROC
    ; Clear the PLATE_INPUT buffer first
    MOV CX, PLATE_LENGTH
    LEA DI, PLATE_INPUT + 2
    MOV AL, '$'
    REP STOSB
    
    ; Display prompt
    LEA DX, REMOVE_PLATE
    MOV AH, 09H
    INT 21H
    
    ; Clear keyboard buffer before reading
    MOV AH, 0CH
    MOV AL, 0
    INT 21H
    
    ; Get plate input
    LEA DX, PLATE_INPUT
    MOV AH, 0AH
    INT 21H
    
    ; Replace carriage return with '$'
    LEA SI, PLATE_INPUT + 1
    MOV CL, [SI]
    MOV CH, 0
    CMP CX, 0
    JE NO_REMOVE_INPUT
    
    INC SI
    ADD SI, CX
    MOV BYTE PTR [SI], '$'
    
NO_REMOVE_INPUT:
    ; New line
    LEA DX, NEWLINE
    MOV AH, 09H
    INT 21H
    
    RET
GET_REMOVAL_PLATE ENDP

; ========== COMPARE STRINGS ==========
COMPARE_STRINGS PROC
    PUSH SI
    PUSH DI
    
COMPARE_LOOP:
    MOV AL, [SI]   ;source index
    MOV BL, [DI]                ;data index
    CMP AL, BL
    JNE STRINGS_NOT_EQUAL
    CMP AL, '$'
    JE STRINGS_EQUAL
    INC SI
    INC DI
    JMP COMPARE_LOOP
    
STRINGS_EQUAL:
    POP DI
    POP SI
    CMP AL, AL  ; Set ZF=1 (equal)
    RET
    
STRINGS_NOT_EQUAL:
    POP DI
    POP SI
    CMP AL, BL  ; Set flags based on comparison
    RET
COMPARE_STRINGS ENDP

; ========== SHOW REVENUE ==========
SHOW_REVENUE_PROC PROC
    LEA DX, TOTAL_REVENUE_MSG
    MOV AH, 09H
    INT 21H
    
    MOV AX, TOTAL_REVENUE
    CALL DISPLAY_NUMBER
    
    ; Display dollar sign
    MOV AH, 02H
    MOV DL, '$'
    INT 21H
    
    ; New line
    LEA DX, NEWLINE
    MOV AH, 09H
    INT 21H
    
    ; Display counters
    CALL DISPLAY_COUNTERS
    
    ; Add space before returning to menu
    LEA DX, DBL_NEWLINE
    MOV AH, 09H
    INT 21H
    
    RET
SHOW_REVENUE_PROC ENDP

; ========== DISPLAY COUNTERS ==========
DISPLAY_COUNTERS PROC
    ; Display car count
    LEA DX, TOTAL_CARS_MSG
    MOV AH, 09H
    INT 21H
    MOV AX, CAR_COUNT
    CALL DISPLAY_NUMBER
    LEA DX, NEWLINE
    MOV AH, 09H
    INT 21H
    
    ; Display bus count
    LEA DX, TOTAL_BUSES_MSG
    MOV AH, 09H
    INT 21H
    MOV AX, BUS_COUNT
    CALL DISPLAY_NUMBER
    LEA DX, NEWLINE
    MOV AH, 09H
    INT 21H
    
    ; Display rickshaw count
    LEA DX, TOTAL_RICKS_MSG
    MOV AH, 09H
    INT 21H
    MOV AX, RICK_COUNT
    CALL DISPLAY_NUMBER
    LEA DX, NEWLINE
    MOV AH, 09H
    INT 21H
    
    ; Display total vehicles
    LEA DX, TOTAL_VEHICLES_MSG
    MOV AH, 09H
    INT 21H
    MOV AX, TOTAL_VEHICLES
    CALL DISPLAY_NUMBER
    LEA DX, NEWLINE
    MOV AH, 09H
    INT 21H
    
    RET
DISPLAY_COUNTERS ENDP

; ========== DISPLAY NUMBER ==========
DISPLAY_NUMBER PROC
    ; Save registers
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    
    ; Prepare buffer
    LEA SI, NUM_BUFFER + 5
    MOV BYTE PTR [SI], '$'
    MOV BX, 10
    
    ; Handle zero case
    CMP AX, 0
    JNE CONVERT_LOOP
    DEC SI
    MOV BYTE PTR [SI], '0'
    JMP DISPLAY_RESULT
    
CONVERT_LOOP:
    DEC SI
    XOR DX, DX
    DIV BX
    ADD DL, '0'
    MOV [SI], DL
    CMP AX, 0
    JNE CONVERT_LOOP
    
DISPLAY_RESULT:
    ; Display the number
    MOV DX, SI
    MOV AH, 09H
    INT 21H
    
    ; Restore registers
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DISPLAY_NUMBER ENDP

END MAIN