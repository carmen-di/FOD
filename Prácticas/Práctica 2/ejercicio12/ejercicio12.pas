program ej12;
const
  valoralto = 9999;
type
  acceso = record
     anio: integer;
     mes: integer;
     dia: integer;
     idUsuario: integer;
     tiempo: real;
  end;
  
  archivo = file of acceso;

procedure crearArchivo(var arc: archivo);
var
  txt: text;
  a: acceso;
  nombre: string;
begin
  assign(txt, 'accesos.txt');
  reset(txt);
  write('Ingrese el nombre del archivo: ');
  readln(nombre);
  assign(arc, nombre);
  rewrite(arc);
  while (not EOF(txt)) do begin
     with a do begin
        readln(txt, anio, mes, dia, idUsuario, tiempo);
        write(arc, a);
     end;
  end;
  writeln('Archivo binario creado');
  close(txt);
  close(arc);
end;

procedure leer(var arc: archivo; var dato: acceso);
begin
  if (not EOF(arc)) then
     read(arc, dato)
  else
     dato.anio:= valoralto;
end;

procedure informe(var arc: archivo);
var
  reg: acceso;
  anio, mesActual, diaActual, idActual: integer;
  totalAnio, totalMes, totalDia, totalUsuario: real;
  encontre: boolean;
begin
  reset(arc);
  writeln('Ingrese el año en el que desea ver el informe');
  readln(anio);
  encontre:= false;
  leer(arc, reg);
  while (reg.anio <> valoralto) and (reg.anio < anio) do
    leer(arc, reg);
  if (reg.anio <> anio) then
    writeln('Año no encontrado')
  else
  begin
    encontre:= true;
    totalAnio:= 0;
    writeln('Anio: ', anio);
    while (reg.anio = anio) do begin
       writeln('  Mes: ', reg.mes);
       mesActual:= reg.mes;
       totalMes:= 0;
       while (reg.anio = anio) and (reg.mes = mesActual) do begin
          writeln('  Dia: ', reg.dia);
          diaActual:= reg.dia;
          totalDia:= 0;
          while (reg.anio = anio) and (reg.mes = mesActual) and (reg.dia = diaActual) do begin
             idActual:= reg.idUsuario;
             totalUsuario:= 0;
             while (reg.anio = anio) and (reg.mes = mesActual) and (reg.dia = diaActual) and (reg.idUsuario = idActual) do begin
                 totalUsuario:= totalUsuario + reg.tiempo;
                 leer(arc, reg);
             end;
             writeln('      idUsuario ', idActual, ' Tiempo Total de acceso en el dia ', diaActual, ' mes ', mesActual, ': ', totalUsuario:0:2);
             totalDia:= totalDia + totalUsuario;
          end;
          writeln('    Tiempo total acceso dia ', diaActual, ' mes ', mesActual, ': ', totalDia:0:2);
          totalMes:= totalMes + totalDia;
       end;
       writeln('  Total tiempo de acceso mes ', mesActual, ': ', totalMes:0:2);
       totalAnio:= totalAnio + totalMes;
    end;
    writeln('Total tiempo de acceso anio: ', totalAnio:0:2);
  end;
  close(arc);
end;

var
  arc: archivo;
begin
  crearArchivo(arc);
  informe(arc);
end.
