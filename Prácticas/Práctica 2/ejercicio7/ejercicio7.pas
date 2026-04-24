program ej7;
const
  valoralto = 9999;
type
  alumno = record
     codigo: integer;
     apellido: string;
     nombre: string;
     cantCursadas: integer;
     cantFinales: integer;
  end;
  
  cursada = record
     codAlumno: integer;
     codMateria: integer;
     anoCursada: integer;
     resultado: string;
  end;
  
  finales = record
     codAlumno: integer;
     codMateria: integer;
     fecha: string;
     nota: integer;
  end;
  
  maestro = file of alumno;
  detalleC = file of cursada;
  detalleF = file of finales;
  
procedure leerC(var archivo: detalleC; var c: cursada);
begin
  if (not EOF(archivo)) then 
     read(archivo, c)
  else 
     c.codAlumno:= valoralto;
end;

procedure leerF(var archivo: detalleF; var f: finales);
begin
  if (not EOF(archivo)) then 
     read(archivo, f)
  else 
     f.codAlumno:= valoralto;
end;

procedure actualizarMaestro(var mae: maestro; var detC: detalleC; var detF: detalleF);
var
  a: alumno;
  c: cursada;
  f: finales;
  codActual: integer;
  totalCursada, totalFinal: integer;
begin
  reset(mae);
  reset(detC);
  reset(detF);
  leerC(detC, c);
  leerF(detF, f);
  while (c.codAlumno <> valoralto) or (f.codAlumno <> valoralto) do begin
     totalCursada:= 0;
     totalFinal:= 0;
     if (c.codAlumno <= f.codAlumno) then
        codActual:= c.codAlumno
     else
        codActual:= f.codAlumno;
     while (c.codAlumno = codActual) do begin
        if (c.resultado = 'aprobado') then
          totalCursada:= totalCursada + 1;
        leerC(detC, c);
     end;
     while (f.codAlumno = codActual) do begin
        if (f.nota >= 4) then
          totalFinal:= totalFinal + 1;
        leerF(detF, f);
     end;
     read(mae, a);   // buscamos al alumno en el maestro
     while (a.codigo <> codActual) do
        read(mae, a);
     a.cantCursadas:= a.cantCursadas + totalCursada;
     a.cantFinales:= a.cantFinales + totalFinal;
     seek(mae, filepos(mae) - 1);
     write(mae, a);
  end;
  writeln('Archivo maestro actualizado');
  close(mae);
  close(detC);
  close(detF);
end;

var
  mae: maestro;
  detc: detalleC;
  detf: detalleF;
begin
  assign(mae, 'alumnos.dat');
  assign(detc, 'cursadas.dat');
  assign(detf, 'finales.dat');
  actualizarMaestro(mae, detc, detf);
end.
