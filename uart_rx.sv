`include "clock_mul.sv"

module uart_rx (
    input clk,
    input rx,
    output reg rx_ready,
    output reg [7:0] rx_data
);

parameter USRC_FREQ = 76800;
parameter UBAUDRATE = 9600;

// STATES: State of the state machine
localparam DATA_BITS = 8;
localparam 
    UINIT = 0, 
    UIDLE = 1,
    URX_DATA = 2,
    USTOP = 3;

logic new_clk;
logic ff_1;
logic ff_2;
logic ready;
logic ff_r1;
logic ff_r2;
logic ff_r3;
integer state_uart = UINIT;
integer count = 0;

// CLOCK MULTIPLIER: Instantiate the clock multiplier
clock_mul clk_mult(
    .src_clk(clk),
    .out_clk(new_clk)
);

// CROSS CLOCK DOMAIN: The rx_ready flag should only be set 1 one for one source 
// clock cycle. Use the cross clock domain technique discussed in class to handle this.
always @(posedge new_clk or negedge new_clk)begin
    ff_1 <= rx;
    ff_2 <= ff_1;
end

always @(negedge clk)begin
    ff_r1 <= ready;
    ff_r2 <= ff_r1;
    ff_r3 <= ff_r2;

    if (ff_r2 == 1 && ff_r3 == 0) begin
        rx_ready = 1;
    end
    else begin
        rx_ready = 0;
    end

end

// STATE MACHINE: Use the UART clock to drive that state machine that receves a byte from the rx signal
// Transition actions
always @(posedge new_clk) begin
    case (state_uart)
        UINIT: state_uart <= UIDLE;
        UIDLE:begin
            state_uart <= (ff_2) ? UIDLE : URX_DATA;
            ready <= 0;
        end
        URX_DATA: begin
            rx_data[count] <= ff_2;
            count <= count + 1;
            if (count < 8)begin
                state_uart <= URX_DATA;
            end
            else begin
                state_uart <= USTOP;
            end
        end
        USTOP: begin
            state_uart <= UIDLE;
            ready <= 1;
            count <= 0;
        end
        default: state_uart = UINIT;
    endcase
end

always @(posedge clk)begin

end

endmodule