module ext.prints;

import operatoren : OperatorenTyp;

import liste;
import zahl;
import text;

import wert;

import std.conv : to;

import core.stdc.stdio : fwrite, stdout;

// @ {} [] # \ || != ~

enum TextTrait : string
{
  reset = "\033[0m",
  bold = "\033[1m",
  underline = "\033[4m",

  fgBlack = "\033[30m",
  fgRed = "\033[31m",
  fgGreen = "\033[32m",
  fgYellow = "\033[33m",
  fgBlue = "\033[34m",
  fgMagenta = "\033[35m",
  fgCyan = "\033[36m",
  fgWhite = "\033[37m",
  fgGrey = "\033[90m",

  bgBlack = "\033[40m",
  bgRed = "\033[41m",
  bgGreen = "\033[42m",
  bgYellow = "\033[43m",
  bgBlue = "\033[44m",
  bgMagenta = "\033[45m",
  bgCyan = "\033[46m",
  bgWhite = "\033[47m"
}

public nothrow @trusted @nogc
void set_pen_trait(TextTrait tt = TextTrait.reset)
{
  string tts = cast(string) tt;
  fwrite(tts.ptr, 1, tts.length, stdout);
}

public nothrow @trusted @nogc
void reset_pen_trait()
{
  set_pen_trait();
}

public nothrow @trusted @nogc
void print(
  scope const(char)[] s,
  scope const(char)[] end = "\n",
  scope const(TextTrait) text_trait = TextTrait.reset)
{
  set_pen_trait(text_trait);

  if (s.length)
    fwrite(s.ptr, 1, s.length, stdout);

  if (end.length)
    fwrite(end.ptr, 1, end.length, stdout);

  if (text_trait != TextTrait.reset)
    set_pen_trait();
}

enum Str_conv_typ
{
  AUSGABE,
  INTERNAL,
  AST,
}

//region REPL
void print_continuation()
{
  set_pen_trait(TextTrait.fgMagenta);
  print("... ", "");
  set_pen_trait(TextTrait.reset);
}

void schreibe_hilfe()
{
  print(
    "Schön dich hier zu sehen. Vor dir hast du GEISS, meine kleine Programmiersprache", "\n", TextTrait
      .fgGreen);

  print(
    `
    Falls du dieses Program zum ersten Mal benutzt, wäre es gescheit ein keines Bischen
    meiner Dokumentation zu lesen, wenn du aber zu faul bist, dann hier einige
    nützliche Informationen:

    varbiable x // Damit erstellst du eine Variable.
    x <- 'Hallo Welt' // So kannst du einen Wert in die Variable schreiben
    schreibe(x) // So kannst du deinen Text in die Ausgabe schreiben.
    
    Um dies Programm zu verlassen, schreibe 'beende programm' in die Eingabe,
    oder drücke ctrl+C auf deiner Tastatur.

    Viel Spass!
  `);
}
//endregion
