import chisel3.iotesters.Driver

object ALUTester extends App {
  println("Running TestBench for ALU")

  Driver(() => new ALU(16)) { c =>
    new ALUTB(c)
  }

  Driver.execute(Array("--generate-vcd-output", "on", "--backend-name", "treadle"), () => new ALU(16)) {
    c => new ALUTB(c)
  }
}
