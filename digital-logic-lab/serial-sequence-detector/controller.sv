`timescale 1ns/1ns
module detector(input clk,rst,X, output logic Y);
	logic [2:0] ns ,ps;
	parameter[2:0] Idle =3'b000, A= 3'b001, B= 3'b010, C= 3'b011, D= 3'b100, E=3'b101;
	always@(ps,X) begin
		ns=3'b000;
		Y=1'b0;
		case(ps)
			Idle : ns= X? A : Idle;
			A : ns= X? A: B;
			B : ns= X? C: Idle;
			C : ns= X? D: B;
			D : ns= X? A: E;
			E : begin
				ns= X? C: Idle;
				Y=1'b1;
			end
		endcase 
	end
	always@(posedge clk)begin
		if(rst)
			ps <= Idle;
		else if(clk)
			ps <= ns;
	end
endmodule

		