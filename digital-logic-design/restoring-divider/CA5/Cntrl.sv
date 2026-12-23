`timescale 1ns/1ns

module RestoringDivider_Controller(
    input logic clk,
    input logic reset,
    input logic start,
    output logic shift,
    output logic done
);
    parameter [1:0]
    IDLE = 0, INIT = 1, SHIFT = 2, DONE = 3;  

    logic [2:0] current_state, next_state;
    logic [3:0] count = 0;

    always @(posedge clk, posedge reset) begin
        if (reset) begin
            current_state <= IDLE;
        end else begin
            current_state <= next_state;
        end
    end

    always @(posedge clk, current_state) begin
        case (current_state)
            IDLE: begin
		  done = 0;
                  count <= 4'd0;
		  if (start) next_state = INIT;
                  else next_state = IDLE;
	    end

            INIT: next_state = start ? INIT : SHIFT;
            
	    SHIFT: begin
                      shift = 1;
		      next_state = (count == 4'd7) ? DONE : SHIFT;
		      count = count + 1;
                   end

            DONE: begin
		shift = 0;
		done = 1;
		count = 4'd0;
		next_state = IDLE;
	    end
            default: next_state = IDLE;
        endcase
    end
endmodule

