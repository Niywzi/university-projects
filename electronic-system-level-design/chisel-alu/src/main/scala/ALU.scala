import chisel3._

class ALU(width: Int) extends Module {
  val io = IO(new Bundle {
    val A = Input(UInt(width.W))
    val B = Input(UInt(width.W))
    val opcode = Input(UInt(3.W))
    val Res = Output(UInt(width.W))
  })

  io.Res := MuxLookup(io.opcode, io.A, Array(
    "b000".U -> io.A,
    "b001".U -> (io.A + io.B),
    "b010".U -> (io.A - io.B),
    "b011".U -> (io.A & io.B),
    "b100".U -> (io.A | io.B),
    "b101".U -> (io.A ^ io.B),
    "b110".U -> io.B,
    "b111".U -> (io.A >> 1)
  ))
}

