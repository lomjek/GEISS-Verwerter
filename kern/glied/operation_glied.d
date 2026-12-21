module glied.operation_glied;

import glied.glied;
import glied.wert_glied;

import ext.prints;
import ext.algorithm : contains;

import operatoren;
import fehler;
import liste;
import zahl;
import wert;

import std.conv : to;

// @ {} [] # \ || != ~

class OperationGlied : Glied
{
  public OperatorenTyp operationenTyp;
  public Glied[2] werte;
  public bool populated = false;

  override void schreibe_baum()
  {
    print("{", "");
    werte[0].schreibe_baum();
    print(" ", "");
    print(operationenTyp.to!string, "");
    print(" ", "");
    werte[1].schreibe_baum();
    print("}", "");
  }

  override Wert verwerte(uint bereich)
  {
    Wert wert1 = werte[0].verwerte(bereich);
    Wert wert2 = werte[1].verwerte(bereich);
    Wert resultat = Wert();

  ots:
    switch (operationenTyp)
    {
    case OperatorenTyp.PLUS:
      resultat = wert1 + wert2;
      break ots;

    case OperatorenTyp.MINUS:
      resultat = wert1 - wert2;
      break ots;

    case OperatorenTyp.MAL:
      resultat = wert1 * wert2;
      break ots;

    case OperatorenTyp.GETEILT:
      resultat = wert1 / wert2;
      break ots;

    case OperatorenTyp.GLEICH:
      resultat = Wert(new bool(wert1 == wert2));
      break ots;

    case OperatorenTyp.GRÖSSER_ALS:
      resultat = Wert(new bool(wert1 > wert2));
      break ots;

    case OperatorenTyp.KLEINER_ALS:
      resultat = Wert(new bool(wert1 < wert2));
      break ots;

    case OperatorenTyp.GRÖSSER_GLEICH:
      resultat = Wert(new bool(wert1 >= wert2));
      break ots;

    case OperatorenTyp.KLEINER_GLEICH:
      resultat = Wert(new bool(wert1 <= wert2));
      break ots;

    case OperatorenTyp.ANFÜGEN:
      if (wert1.typ != WertTyp.LISTE)
        throw new Fehler("Man kann nur Listen Elemente anfügen.");

      Liste* l = wert1.liste;

      (*l).anfügen(wert2);
      break ots;

    default:
      throw new Fehler(
        "Dieser Operator wurde nicht implementiert..." ~ operationenTyp.to!string);
    }
    return resultat;
  }

  override public bool ist_vollständig()
  {
    return (werte[0]!is null) && (werte[1]!is null);
  }

  this(OperatorenTyp op_typ)
  {
    operationenTyp = op_typ;
  }

  this(OperatorenTyp op_typ, Glied wert1, Glied wert2)
  {
    operationenTyp = op_typ;
    werte[0] = wert1;
    werte[1] = wert2;
  }

  override string toString() const
  {
    return "G(OPERATOR | " ~ this.operationenTyp.to!string ~ ")";
  }
}

// TODO: Muss entfernt werden.
// War nur temporär, damit neue_linien etc funktionieren.
class SeparatorGlied : Glied
{
  override public void schreibe_baum()
  {
    print("[SEPARATOR]", "");
  }

  override public Wert verwerte(uint bereich)
  {
    return Wert(WertTyp.INVALID, null);
  }

  override public bool ist_vollständig()
  {
    return true;
  }

  override string toString() const
  {
    return "G(SEPARATOR)";
  }
}
