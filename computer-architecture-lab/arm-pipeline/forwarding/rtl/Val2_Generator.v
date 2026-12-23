`timescale 1ns/1ps
module Val2_Generator(input [31:0] Val_Rm, input [11:0] shift_operand,
    input imm, is_memory, C_in, output reg [31:0] Val2);
    wire [31:0] immediate_value={24'd0,shift_operand[7:0]};
    wire [4:0] rotate_amount={shift_operand[11:8],1'b0};
    wire [4:0] shift_amount=shift_operand[11:7];
    always @* begin
        if(is_memory) Val2={20'd0,shift_operand};
        else if(imm) begin
            if(rotate_amount==0) Val2=immediate_value;
            else Val2=(immediate_value>>rotate_amount) | (immediate_value<<(32-rotate_amount));
        end else begin
            case(shift_operand[6:5])
                2'b00: Val2=Val_Rm<<shift_amount;
                2'b01: Val2=(shift_amount==0) ? 32'd0 : (Val_Rm>>shift_amount);
                2'b10: begin
                    if(shift_amount==0) Val2={32{Val_Rm[31]}};
                    else Val2=$signed(Val_Rm)>>>shift_amount;
                end
                2'b11: begin
                    if(shift_amount==0) Val2={C_in,Val_Rm[31:1]};
                    else Val2=(Val_Rm>>shift_amount) | (Val_Rm<<(32-shift_amount));
                end
            endcase
        end
    end
endmodule
