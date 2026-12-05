# ----------------------------------------------------------------------------
# 100 MHz Clock (G10 is a dedicated global clock MRCC pin on ZedBoard)
# ----------------------------------------------------------------------------
set_property PACKAGE_PIN Y9 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 -name sys_clk_pin -waveform {0.000 5.000} [get_ports clk]

# ----------------------------------------------------------------------------
# Push Buttons (Active-High on ZedBoard by default; used here as designated)
# ----------------------------------------------------------------------------
# BTNC (Center Button) -> reset_n
set_property PACKAGE_PIN P16 [get_ports reset_n]
set_property IOSTANDARD LVCMOS18 [get_ports reset_n]

# BTNR (Right Button) -> enter_button
set_property PACKAGE_PIN R18 [get_ports enter_button]
set_property IOSTANDARD LVCMOS18 [get_ports enter_button]

# ----------------------------------------------------------------------------
# Slide Switches (Bank 35, 1.8V / 2.5V or 3.3V selectable; LVCMOS18 standard)
# ----------------------------------------------------------------------------
# SW0 -> door_sensor
set_property PACKAGE_PIN F22 [get_ports door_sensor]
set_property IOSTANDARD LVCMOS18 [get_ports door_sensor]

# SW1 & SW2 -> pass_digit1[0] & [1]
set_property PACKAGE_PIN G22 [get_ports {pass_digit1[0]}]
set_property IOSTANDARD LVCMOS18 [get_ports {pass_digit1[0]}]
set_property PACKAGE_PIN H22 [get_ports {pass_digit1[1]}]
set_property IOSTANDARD LVCMOS18 [get_ports {pass_digit1[1]}]

# SW3 & SW4 -> pass_digit2[0] & [1]
set_property PACKAGE_PIN F21 [get_ports {pass_digit2[0]}]
set_property IOSTANDARD LVCMOS18 [get_ports {pass_digit2[0]}]
set_property PACKAGE_PIN H19 [get_ports {pass_digit2[1]}]
set_property IOSTANDARD LVCMOS18 [get_ports {pass_digit2[1]}]

# ----------------------------------------------------------------------------
# Onboard LEDs (Bank 33, LVCMOS33)
# ----------------------------------------------------------------------------
# LD0 -> door_lock (1 = Unlock / Relay closed)
set_property PACKAGE_PIN T22 [get_ports door_lock]
set_property IOSTANDARD LVCMOS33 [get_ports door_lock]

# LD1 to LD4 -> State Status LEDs
set_property PACKAGE_PIN T21 [get_ports {status_leds[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {status_leds[0]}]
set_property PACKAGE_PIN U22 [get_ports {status_leds[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {status_leds[1]}]
set_property PACKAGE_PIN V22 [get_ports {status_leds[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {status_leds[2]}]
set_property PACKAGE_PIN W22 [get_ports {status_leds[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {status_leds[3]}]

# LD6 -> RED_LED (Error / Locked Entry)
set_property PACKAGE_PIN U19 [get_ports RED_LED]
set_property IOSTANDARD LVCMOS33 [get_ports RED_LED]

# LD7 -> GREEN_LED (Access Granted)
set_property PACKAGE_PIN U14 [get_ports GREEN_LED]
set_property IOSTANDARD LVCMOS33 [get_ports GREEN_LED]