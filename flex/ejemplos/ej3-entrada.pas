PROGRAM media;
{ calcula la media de dos números }
var a, b: integer;
    m: real;
begin
  a := 10;
  b := 25;
  m := (a + b) / 2.0;
  if m >= 1.5e1 then
    writeln('aprobado')
  else
    writeln('suspenso');
  a := a # 3
end.
