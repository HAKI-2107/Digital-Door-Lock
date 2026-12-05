`timescale 1ns / 1ps

module digital_door_lock_zedboard (
    input  wire       clk,          // G10 - 100 MHz oscillator
    input  wire       reset_n,      // P16 - BTNC (Center button as Active-Low reset)
    input  wire       door_sensor,  // F22 - SW0  (1 = Person present / sensor active)
    input  wire       enter_button, // R18 - BTNR (Right button to submit combination)
    input  wire [1:0] pass_digit1,  // G22, H22 - SW1, SW2 (First digit)
    input  wire [1:0] pass_digit2,  // F21, H19 - SW3, SW4 (Second digit)
    output reg        door_lock,    // T22 - LD0  (1 = Unlocked/Solenoid Energized)
    output wire       GREEN_LED,    // U14 - LD7  (Access Granted - Blinking)
    output wire       RED_LED,      // T18 - LD6  (Access Denied/Standby)
    output reg  [3:0] status_leds   // V22, W22, U19, U21 - LD1 to LD4 (State Monitor)
);

    // FSM State Encoding
    localparam [1:0] LOCKED_IDLE = 2'b00,
                     ENTER_PASS  = 2'b01,
                     WRONG_PASS  = 2'b10,
                     UNLOCKED    = 2'b11;

    reg [1:0] current_state, next_state;

    // Prescalers and Timers
    reg [31:0] unlock_timer;
    reg [25:0] blink_counter;  // ~1.5 Hz blinking clock divider
    reg        red_reg;
    reg        green_reg;

    // Target Passcode: Digit 1 = "01", Digit 2 = "10"
    localparam [1:0] CORRECT_DIGIT1 = 2'b01;
    localparam [1:0] CORRECT_DIGIT2 = 2'b10;
    localparam [31:0] UNLOCK_TIMEOUT = 32'd100_000_000; // ~1 sec auto-relock at 100 MHz

    // ----------------------------------------------------
    // FSM: State Transition Register
    // ----------------------------------------------------
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n)
            current_state <= LOCKED_IDLE;
        else
            current_state <= next_state;
    end

    // ----------------------------------------------------
    // FSM: Next-State Logic
    // ----------------------------------------------------
    always @(*) begin
        case (current_state)
            LOCKED_IDLE: begin
                if (door_sensor)
                    next_state = ENTER_PASS;
                else
                    next_state = LOCKED_IDLE;
            end

            ENTER_PASS: begin
                if (enter_button) begin
                    if (pass_digit1 == CORRECT_DIGIT1 && pass_digit2 == CORRECT_DIGIT2)
                        next_state = UNLOCKED;
                    else
                        next_state = WRONG_PASS;
                end else if (!door_sensor) begin
                    next_state = LOCKED_IDLE;
                end else begin
                    next_state = ENTER_PASS;
                end
            end

            WRONG_PASS: begin
                if (enter_button) begin
                    if (pass_digit1 == CORRECT_DIGIT1 && pass_digit2 == CORRECT_DIGIT2)
                        next_state = UNLOCKED;
                    else
                        next_state = WRONG_PASS;
                end else if (!door_sensor) begin
                    next_state = LOCKED_IDLE;
                end else begin
                    next_state = WRONG_PASS;
                end
            end

            UNLOCKED: begin
                if ((unlock_timer >= UNLOCK_TIMEOUT) || !door_sensor)
                    next_state = LOCKED_IDLE;
                else
                    next_state = UNLOCKED;
            end

            default: next_state = LOCKED_IDLE;
        endcase
    end

    // ----------------------------------------------------
    // Timers: Auto-Relock & LED Blinker
    // ----------------------------------------------------
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            unlock_timer  <= 32'd0;
            blink_counter <= 26'd0;
        end else begin
            blink_counter <= blink_counter + 1'b1;

            if (current_state == UNLOCKED)
                unlock_timer <= unlock_timer + 1'b1;
            else
                unlock_timer <= 32'd0;
        end
    end

    // ----------------------------------------------------
    // Output Actuators and Diagnostic LEDs
    // ----------------------------------------------------
    always @(posedge clk) begin
        case (current_state)
            LOCKED_IDLE: begin
                door_lock   <= 1'b0;
                green_reg   <= 1'b0;
                red_reg     <= 1'b0;
                status_leds <= 4'b0001; // LD1 active: Idle / Locked
            end

            ENTER_PASS: begin
                door_lock   <= 1'b0;
                green_reg   <= 1'b0;
                red_reg     <= 1'b1; // Steady red awaiting input
                status_leds <= 4'b0010; // LD2 active: Input required
            end

            WRONG_PASS: begin
                door_lock   <= 1'b0;
                green_reg   <= 1'b0;
                red_reg     <= blink_counter[24]; // Blinking red
                status_leds <= 4'b0100; // LD3 active: Error
            end

            UNLOCKED: begin
                door_lock   <= 1'b1; // Solenoid energized / Door unlocked
                green_reg   <= blink_counter[24]; // Blinking green
                red_reg     <= 1'b0;
                status_leds <= 4'b1000; // LD4 active: Unlocked
            end

            default: begin
                door_lock   <= 1'b0;
                green_reg   <= 1'b0;
                red_reg     <= 1'b0;
                status_leds <= 4'b0000;
            end
        endcase
    end

    assign GREEN_LED = green_reg;
    assign RED_LED   = red_reg;

endmodule