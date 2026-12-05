module ext.enums;

import core.memory : GC;

T[] enum_werte(T)() if (is(T == enum))
{
  enum werte = __traits(allMembers, T);

  static if (werte.length == 0)
  {
    return [];
  }
  else
  {
    T* e_werte = cast(T*) GC.malloc(T.sizeof * werte.length, GC.BlkAttr.NO_SCAN);
    size_t uniqueCount = 0;

    static foreach (w; werte)
    {
      {
        T e_wert = __traits(getMember, T, w);
        bool dublikat = false;
        for (size_t i = 0; i < uniqueCount; ++i)
        {
          if (e_werte[i] == e_wert)
          {
            dublikat = true;
            break;
          }
        }
        if (!dublikat)
        {
          e_werte[uniqueCount++] = e_wert;
        }
      }
    }

    return e_werte[0 .. uniqueCount];
  }
}
