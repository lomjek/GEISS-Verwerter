module app;

import repl;
import interpreter;

import variablen.speicher;
import wert;
import zahl;

import ext.prints;
import ext.datei;

import std.conv : to;

// @ {} [] # \ || != ~

int main(string[] args)
{
  if (args.length == 1)
  {
    repl_mode = true;

    print("Willkommen bei GEISS! Version: <Alpha.1 + X>", "\n", TextTrait.fgGreen);

    enter_repl_loop();

    return bekomme_return_status;
  }

  if (args.length == 2)
  {
    dstring file = args[1].to!dstring;
    dstring datei_inhalt = datei_lesen(file);

    interpretiere(datei_inhalt);

    return bekomme_return_status;
  }

  print("Entweder ohne Argumente für REPL, oder aber mit einer Datei, als Argument....");
  return 1;
}
