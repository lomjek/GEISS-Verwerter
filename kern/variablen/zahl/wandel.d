module zahl.wandel;

import std.conv : to;
import std.array : split;
import std.range : retro;
import std.math : trunc;
import std.bitmanip : nativeToLittleEndian, littleEndianToNative;

import ext.prints : Str_conv_typ;

import zahl.zahl : Zahl;
import zahl.gzahl : Gzahl;
import zahl.nzahl : Nzahl;
import zahl.bruch;
import zahl.helfer;

public pure nothrow @safe @nogc
bool ist_zahl(string wort)
{
  bool allDigits = wort.length > 0;

  foreach (char c; wort)
  {
    if (c < '0' || c > '9')
    {
      allDigits = false;
      break;
    }
    // Hier kann ich, wenn ich will für andere Zeichen überprüfen wie 4e10 'e'
  }

  return allDigits;
}

//region ALS_ZAHL => ZAHL
private pure nothrow @safe @nogc
ubyte ziffer(char z)
{
  switch (z)
  {
  case '0':
    return 0;
  case '1':
    return 1;
  case '2':
    return 2;
  case '3':
    return 3;
  case '4':
    return 4;
  case '5':
    return 5;
  case '6':
    return 6;
  case '7':
    return 7;
  case '8':
    return 8;
  case '9':
    return 9;
  case 'A':
  case 'a':
    return 10;
  case 'B':
  case 'b':
    return 11;
  case 'C':
  case 'c':
    return 12;
  case 'D':
  case 'd':
    return 13;
  case 'E':
  case 'e':
    return 14;
  case 'F':
  case 'f':
    return 15;
  default:
    return 0;
  }
}

/// ALS ZAHL str => ubyte[]
private
Nzahl als_zahl_us(string wort, ubyte basis = 10)
{
  if (wort.length == 0 || basis < 2 || basis > 16 || !wort.ist_zahl)
    return Nzahl();

  Nzahl fertig;

  foreach (char c; wort)
  {
    ubyte stelle = ziffer(c);

    if (stelle >= basis)
      return Nzahl();

    fertig = fertig * Nzahl([basis]) + Nzahl(stelle);
  }

  return fertig;
}

/// ALS ZAHL ulong => ubyte[]
private ubyte[] als_zahl_uu(ulong num)
{
  ubyte[] resultat;

  if (num == 0)
  {
    return [0];
  }

  while (num > 0)
  {
    resultat ~= to!ubyte(num % 256);
    num /= 256;
  }

  return resultat;
}

Zahl als_zahl(string wort)
{
  string vor_komma_stellen;
  string nach_komma_stellen;
  bool positiv = true;

  if (wort[0] == '-')
  {
    positiv = false;
    wort = wort[1 .. wort.length];
  }

  string[] parts = wort.split(".");

  if (parts.length == 1)
    vor_komma_stellen = wort;

  else if (parts.length > 2)
    throw new Exception("Nur ein . pro Zahl ist möglich.");

  else
  {
    vor_komma_stellen = parts[0];
    nach_komma_stellen = parts[1];
  }

  Nzahl vor_komma = als_zahl_us(vor_komma_stellen);

  Bruch bruch;

  if (nach_komma_stellen != "")
  {
    Nzahl nach_komma = als_zahl_us(nach_komma_stellen);
    ubyte[] nach_komma_länge = als_zahl_uu(nach_komma_stellen.length);

    bruch = Bruch(Nzahl(nach_komma), Nzahl(potenz(Nzahl([10]), Nzahl(nach_komma_länge))));
  }

  return Zahl(Gzahl(vor_komma, positiv), bruch);
}
//endregion

/// Es nimmt die letzten vier ubytes und stopfft Sie in ein int.
/// Keine garantie, wie negative Zahlen funktionieren werden.
int als_int(const Nzahl liste, bool throw_on_overflow = true)
{
  if (liste.länge > 4 && throw_on_overflow)
  {
    throw new Exception("Die Zahl ist zu gross für die Umwandlung in ein ubyte");
  }

  ubyte[4] kurze_liste = 0;

  if (liste.länge > 4)
  {
    kurze_liste[] = liste.werte[liste.länge - 4 .. liste.länge];
  }
  else if (liste.länge > 0 && liste.werte !is null)
  {
    kurze_liste[0 .. liste.länge] = liste.werte[0 .. liste.länge];
  }

  int resultat = cast(int) kurze_liste[0]
    | (cast(int) kurze_liste[1] << 8)
    | (
      cast(
        int) kurze_liste[2] << 16)
    | (cast(int) kurze_liste[3] << 24);

  return resultat;
}

size_t als_size_t(const Nzahl liste, bool throw_on_overflow = true)
{
  if (liste.länge > size_t.sizeof && throw_on_overflow)
  {
    throw new Exception("Die Zahl ist zu gross für die Umwandlung in ein size_t");
  }

  ubyte[size_t.sizeof] kurze_liste = 0;

  if (liste.länge > size_t.sizeof)
  {
    kurze_liste[] = liste.werte[liste.länge - size_t.sizeof .. liste.länge];
  }
  else if (liste.länge > 0 && liste.werte !is null)
  {
    kurze_liste[0 .. liste.länge] = liste.werte[0 .. liste.länge];
  }

  size_t resultat = 0;
  static foreach (i; 0 .. size_t.sizeof)
  {
    resultat |= cast(size_t) kurze_liste[i] << (i * 8);
  }

  return resultat;
}

//MARK: als_string
string als_string(const(ubyte[]) num)
{
  if (num.length == 0)
  {
    return "0";
  }

  ubyte[] digits;
  digits ~= 0;

  foreach (uint rest; num.retro)
  {
    for (size_t j = 0; j < digits.length; j++)
    {
      uint prod = digits[j] * 256 + rest;
      digits[j] = cast(ubyte)(prod % 10);
      rest = prod / 10;
    }
    while (rest > 0)
    {
      digits ~= cast(ubyte)(rest % 10);
      rest /= 10;
    }
  }

  char[] result;
  result.length = digits.length;
  for (size_t i = 0; i < digits.length; i++)
  {
    result[i] = cast(char)('0' + digits[digits.length - 1 - i]);
  }

  return cast(string) result;
}

//Nzahl
string als_string_schön(const Nzahl n)
{
  return als_string(n.werte[0 .. n.länge]);
}

string als_string_internal(const Nzahl n)
{
  return "Nz(" ~ n.länge.to!string ~ " | " ~ n.werte.to!string ~ ")";
}

string als_string(const Nzahl n, Str_conv_typ typ = Str_conv_typ.AUSGABE)
{
  if (typ == Str_conv_typ.INTERNAL)
    return als_string_internal(n);

  return als_string_schön(n);
}

//Gzahl
string als_string_schön(const Gzahl g)
{
  if (g.positiv == false)
    return "-" ~ als_string(Nzahl(g.grösse.werte, g.grösse.länge));
  else
    return als_string(Nzahl(g.grösse.werte, g.grösse.länge));
}

string als_string_internal(const Gzahl g)
{
  return "Gz(" ~ g.länge.to!string ~ " | " ~ g.positiv.to!string ~ " | " ~ g.werte.to!string ~ ")";
}

string als_string(const Gzahl g, Str_conv_typ typ = Str_conv_typ.AUSGABE)
{
  if (typ == Str_conv_typ.INTERNAL)
    return als_string_internal(g);

  return als_string_schön(g);
}

//Zahl
string als_string_schön(const Zahl zahl)
{
  Zahl z = Zahl(zahl);
  string result = "";

  if (z.vor_komma.positiv == false)
    result ~= "-";

  result ~= als_string(Nzahl(z.werte, z.länge));

  if (z.nach_komma.zähler.länge != 0 && z.nach_komma.nenner.länge != 0)
  {
    result ~= ".";
    result ~= als_string(z.nach_komma).split(".")[1];
  }

  return result;
}

string als_string_internal(const Zahl z)
{
  return "Z(" ~ z.länge.to!string ~ " | " ~ z.positiv.to!string ~ " | " ~ z
    .werte.to!string ~ " | " ~ z.nach_komma.als_string_internal ~ ")";
}

string als_string(const Zahl z, Str_conv_typ typ = Str_conv_typ.AUSGABE)
{
  if (typ == Str_conv_typ.INTERNAL)
    return als_string_internal(z);

  return als_string_schön(z);
}

// Bruch
private pure nothrow @safe
ubyte[] floatToLittleEndianBytes(float value)
{
  ulong integerPart = (value >= cast(float) ulong.max) ? ulong.max : cast(ulong) trunc(value);

  size_t byteCount = 1;

  while (byteCount < ulong.sizeof &&
    (integerPart >> (byteCount * 8)) != 0)
  {
    ++byteCount;
  }

  ubyte[] result = new ubyte[byteCount];

  foreach (i; 0 .. byteCount)
  {
    result[i] = cast(ubyte)(integerPart >> (i * 8));
  }

  return result;
}

private pure nothrow @safe
float littleEndianBytesToFloat(const(ubyte)[] bytes)
{
  ulong integerPart = 0;

  foreach (i, value; bytes)
  {
    if (i >= ulong.sizeof)
      break;

    integerPart |= cast(ulong) value << (i * 8);
  }

  return cast(float) integerPart;
}

string als_string_schön(const Bruch b, size_t precision = 4)
{
  const Nzahl float_max = Nzahl(floatToLittleEndianBytes(float.max));

  Nzahl zähler = Nzahl(b.zähler);
  Nzahl nenner = Nzahl(b.nenner);

  size_t max_size = zähler.länge > nenner.länge ? zähler.länge : nenner.länge;

  zähler = right_pad(zähler, max_size);
  nenner = right_pad(nenner, max_size);

  if (max_size > precision)
  {
    zähler = Nzahl(zähler.werte[max_size - precision .. max_size]);
    nenner = Nzahl(nenner.werte[max_size - precision .. max_size]);
  }

  while (zähler > float_max || nenner > float_max)
  {
    zähler = zähler / Nzahl([0x00, 0x01]);
    nenner = nenner / Nzahl([0x00, 0x01]);
  }

  float oben = littleEndianBytesToFloat(zähler.werte[0 .. zähler.länge]);
  float unten = littleEndianBytesToFloat(nenner.werte[0 .. nenner.länge]);

  float resultat = oben / unten;

  return resultat.to!string;
}

string als_string_internal(const Bruch b)
{
  return "B(" ~ b.zähler.als_string_internal ~ " | " ~ b.nenner.als_string_internal ~ ")";
}

string als_string(const Bruch b, Str_conv_typ typ = Str_conv_typ.AUSGABE)
{
  if (typ == Str_conv_typ.INTERNAL)
    return als_string_internal(b);

  return als_string_schön(b);
}
