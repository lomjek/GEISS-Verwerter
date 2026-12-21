module glied.schleife_glied;

import ext.prints;

import glied.block_glied : BlockGlied;
import glied.glied : Glied;
import glied.signal_glied : Signal, SignalTyp;
import glied.variablen_glied : Erstelle_Variable_Glied;

import wert;
import zahl;
import fehler;
import variablen.speicher;
import variablen.variable;
import liste;

import std.conv : to;

// @ {} [] # \ || != ~

//MARK: SOLANGE
class Solange_BlockGlied : BlockGlied
{
  Glied bedingung;

  override public void schreibe_baum()
  {
    print("[SOLANGE ", "");
    bedingung.schreibe_baum();
    print("]{", "");
    schreibe_glied_liste(this.aktionen);
    print("}", "");
  }

  private bool erfüllt(uint bereich)
  {
    Wert wert_bedingung = bedingung.verwerte(bereich);
    return wert_bedingung.ist_wahr;
  }

  override public Wert verwerte(uint bereich)
  {
    try
    {
      while (erfüllt(bereich))
      {
        verwerte_glieder_liste(bereich, aktionen);
      }
    }
    catch (Signal s)
    {
      if (s.signal_typ != SignalTyp.BEENDE_SCHLEIFE)
        throw s;
    }
    return Wert(WertTyp.INVALID, null);
  }

  override public bool ist_vollständig()
  {
    return (bedingung !is null);
  }

  override string toString() const
  {
    return "G(SOLANGE | " ~ aktionen.length.to!string ~ ")";
  }
}

//MARK: WIEDERHOLE
class Wiederhole_BlockGlied : BlockGlied
{
  Glied wiederholungen;

  private Nzahl gebrauchte_wiederholungen;
  private Nzahl gemachte_wiederholungen = Nzahl();

  override public void schreibe_baum()
  {
    print("[WIEDERHOLE ", "");
    wiederholungen.schreibe_baum();
    print("]{", "");
    schreibe_glied_liste(this.aktionen);
    print("}", "");
  }

  override public Wert verwerte(uint bereich)
  {
    Wert wdh = wiederholungen.verwerte(bereich);

    if (wdh.typ == WertTyp.NATÜRLICHE_ZAHL)
    {
      gebrauchte_wiederholungen = Nzahl(*cast(Nzahl*) wdh.wert);
    }
    else if (wdh.typ == WertTyp.GANZE_ZAHL)
    {
      gebrauchte_wiederholungen = Nzahl((*cast(Gzahl*) wdh.wert).grösse);
    }
    else if (wdh.typ == WertTyp.ZAHL)
    {
      gebrauchte_wiederholungen = Nzahl((*cast(Zahl*) wdh.wert).grösse);
    }

    try
    {
      while (gebrauchte_wiederholungen > gemachte_wiederholungen)
      {
        gemachte_wiederholungen = gemachte_wiederholungen + Nzahl([1]);

        verwerte_glieder_liste(bereich, aktionen);
      }
    }
    catch (Signal s)
    {
      if (s.signal_typ != SignalTyp.BEENDE_SCHLEIFE)
        throw s;
    }

    gemachte_wiederholungen = Nzahl();

    return Wert(WertTyp.INVALID, null);
  }

  override public bool ist_vollständig()
  {
    return (wiederholungen !is null);
  }

  override string toString() const
  {
    return "G(WIEDERHOLE | " ~ aktionen.length.to!string ~ ")";
  }
}

//MARK: PRO VON
class Pro_Von_BlockGlied : BlockGlied
{
  dstring var_name;
  Wert init_wert;
  VariablenTyp var_typ;

  Glied liste;

  override public void schreibe_baum()
  {
    print("[PRO ", "");
    print(var_name.to!string, "");
    print(" VON ", "");

    if (liste !is null)
      liste.schreibe_baum();

    print("]{", "");
    schreibe_glied_liste(this.aktionen);
    print("}", "");
  }

  override public Wert verwerte(uint bereich)
  {
    if (init_wert.typ != WertTyp.INVALID)
      erstelle_variable(bereich, var_name, VariablenTyp.FIX, new Wert(init_wert)); // TODO: Es wird in Zukunft ein neues System mit dem Bereich brauchen, falls der variablenname schon besetzt ist.

    else
      erstelle_variable(bereich, var_name, VariablenTyp.VARIABEL, null);

    Wert list = liste.verwerte(bereich);

    if (list.typ != WertTyp.LISTE)
      throw new Fehler("Man kann nur durch Listen iterieren.");

    Liste l = *list.liste;

    try
    {
      foreach (Wert wert; l.werte)
      {
        setze_variable(bereich, var_name, new Wert(wert));

        verwerte_glieder_liste(bereich, aktionen);
      }
    }
    catch (Signal s)
    {
      if (s.signal_typ != SignalTyp.BEENDE_SCHLEIFE)
      {
        lösche_variable(bereich, var_name);
        throw s;
      }
    }

    lösche_variable(bereich, var_name);

    return Wert(WertTyp.INVALID, null);
  }

  override public bool ist_vollständig()
  {
    return (var_name.length != 0) && (liste !is null);
  }

  override string toString() const
  {
    return "G(PRO_VON | " ~ aktionen.length.to!string ~ ")";
  }
}
