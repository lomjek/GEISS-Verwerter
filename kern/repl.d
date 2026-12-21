module repl;

import std.stdio : readln;
import std.conv : to;

import ext.string : dchar_from_string, strip;
import ext.prints;

import glied.signal_glied : Signal, SignalTyp;

debug
{
  import variablen.speicher : dump_speicher;
}

import fehler;

import interpreter;

// @ {} [] # \ || != ~

void enter_repl_loop()
{
  while (true)
  {
    try
    {
      print(">>> ", "", TextTrait.fgMagenta);

      dchar[] repl_linie = [];
      readln(repl_linie);

      repl_linie = repl_linie.strip;

      if (repl_linie == "leere".dchar_from_string)
      {
        print("\x1b[2J\x1b[H");
        continue;
      }
      else if (repl_linie == "memdump".dchar_from_string)
      {
        debug
        {
          dump_speicher;
          continue;
        }
      }
      else if (repl_linie == "hilfe".dchar_from_string)
      {
        schreibe_hilfe();
        continue;
      }
      else if (repl_linie == null || repl_linie.length == 0)
      {
        continue;
      }

      dstring repl_dstring = repl_linie.to!dstring;

      interpretiere(repl_dstring);
    }
    catch (Fehler fehler)
    {
      print(fehler.msg, "\n", TextTrait.fgRed);
    }
    catch (Signal s)
    {
      break;
    }
  }
}
