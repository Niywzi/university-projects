import chisel3.stage.ChiselStage

object ALUMaker extends App {
  println("Generating Verilog for ALU")
  (new ChiselStage).emitVerilog(new ALU(16), Array("--target-dir", "Verilog"))
}
