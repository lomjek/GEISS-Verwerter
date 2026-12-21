module glied.block_glied;

import glied.glied;
import glied.signal_glied : Signal, SignalTyp;

import wert;

import interpreter : repl_mode;

import ext.prints : Str_conv_typ, print, TextTrait;

import std.conv : to;

// @ {} [] # \ || != ~

class BlockGlied : Glied
{
  public Glied[] aktionen;

  override public void schreibe_baum()
  {
    print("[BLOCK]{", "");
    schreibe_glied_liste(this.aktionen);
    print("}", "");
  }

  protected void schreibe_glied_liste(Glied[] glied_liste)
  {
    bool first = true;
    foreach (Glied aktion; glied_liste)
    {
      if (!first)
        print(", ", "");

      aktion.schreibe_baum;
      first = false;
    }

  }

  override public Wert verwerte(uint bereich)
  {
    verwerte_glieder_liste(bereich, this.aktionen);
    return Wert(WertTyp.INVALID, null);
  }

  public void verwerte_glieder_liste(uint bereich, Glied[] aktionen)
  {
    foreach (Glied aktion; aktionen)
    {
      Wert resultat = aktion.verwerte(bereich);
      debug
      {
        print("Rückgabewert: ", "");
        print(resultat.als_string(Str_conv_typ.INTERNAL));
      }
    }
  }

  override public bool ist_vollständig()
  {
    return false;
  }

  override string toString() const
  {
    return "G(BLOCK | " ~ aktionen.length.to!string ~ ")";
  }

  this()
  {
  }

  this(Glied[] glieder_liste)
  {
    this.aktionen = glieder_liste;
  }
}

class Programm_BlockGlied : BlockGlied
{
  override public Wert verwerte(uint bereich = 0)
  {
    Wert resultat;
    try
    {
      resultat = super.verwerte(0);
    }
    catch (Signal s)
    {
      if (repl_mode)
      {
        throw s;
      }
      resultat = Wert(WertTyp.INVALID, null);
      if (s.signal_typ != SignalTyp.BEENDE_PROGRAMM)
        print("WARNUNG: Das Programm wurde mit einem invalidem Signal beendet.", TextTrait.fgYellow);
    }

    return resultat;
  }

  override public bool ist_vollständig()
  {
    return true;
  }

  override string toString() const
  {
    return "G(PROGRAMM | " ~ aktionen.length.to!string ~ ")";
  }
}

//MARK: FALLS
class Falls_BlockGlied : BlockGlied
{
  public Glied bedingung;

  override public void schreibe_baum()
  {
    print("[FALLS ", "");
    if (bedingung !is null)
      bedingung.schreibe_baum();
    print("]{", "");
    schreibe_glied_liste(aktionen);
    print("}", "");
  }

  override public Wert verwerte(uint bereich)
  {
    Wert wert_bedingung = this.bedingung.verwerte(bereich);
    if (wert_bedingung.ist_wahr)
    {
      verwerte_glieder_liste(bereich, this.aktionen);
    }

    return Wert(WertTyp.INVALID, null);
  }

  override public bool ist_vollständig()
  {
    return (bedingung !is null) && (aktionen.length !is 0);
  }

  override string toString() const
  {
    return "G(FALLS | " ~ aktionen.length.to!string ~ ")";
  }
}

class Sonst_BlockGlied : BlockGlied
{
  override public void schreibe_baum()
  {
    print("(Sonst_Block) INVALID", "");
  }

  override public Wert verwerte(uint bereich)
  {
    return Wert(WertTyp.INVALID, null);
  }

  override public bool ist_vollständig()
  {
    return aktionen.length > 0;
  }

  override string toString() const
  {
    return "G(SONST | " ~ (aktionen.length)
      .to!string ~ ")";
  }
}

class Falls_Sonst_BlockGlied : Falls_BlockGlied
{
  public Glied[] sonst_aktionen;

  override public void schreibe_baum()
  {
    print("[FALLS ", "");
    bedingung.schreibe_baum();
    print("]{{", "");
    schreibe_glied_liste(this.aktionen);
    print("} / {", "");
    schreibe_glied_liste(this.sonst_aktionen);
    print("}}", "");
  }

  override public Wert verwerte(uint bereich)
  {
    Wert wert_bedingung = bedingung.verwerte(bereich);

    if (wert_bedingung.ist_wahr)
    {
      verwerte_glieder_liste(bereich, aktionen);
    }
    else
    {
      verwerte_glieder_liste(bereich, sonst_aktionen);
    }

    return Wert(WertTyp.INVALID, null);
  }

  override public bool ist_vollständig()
  {
    return (bedingung !is null) && (aktionen.length !is 0) && (sonst_aktionen.length != 0);
  }

  this(Falls_BlockGlied f_bgl, Sonst_BlockGlied s_bgl)
  {
    this.aktionen = f_bgl.aktionen;
    this.bedingung = f_bgl.bedingung;
    this.sonst_aktionen = s_bgl.aktionen;
  }

  override string toString() const
  {
    return "G(FALLS / SONST | " ~ (aktionen.length)
      .to!string ~ "/" ~ (sonst_aktionen.length).to!string ~ ")";
  }
}
