import chisel3._
import chisel3.iotesters.PeekPokeTester

class ALUTB(c: ALU) extends PeekPokeTester(c) {
  val A = 15
  val B = 3

  def testOpcode(op: Int, expected: Int): Unit = {
    poke(c.io.A, A)
    poke(c.io.B, B)
    poke(c.io.opcode, op)
    step(1)
    expect(c.io.Res, expected)
  }

  testOpcode(0, A)
  testOpcode(1, A + B)
  testOpcode(2, A - B)
  testOpcode(3, A & B)
  testOpcode(4, A | B)
  testOpcode(5, A ^ B)
  testOpcode(6, B)
  testOpcode(7, A >> 1)
}
