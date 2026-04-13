program ej3;
const
  valoralto = 'ZZZ';
type
  reg_maestro = record
     provincia: string;
	 alfabetizados: integer;
     encuestados: integer;
  end;
  
  reg_detalle = record
     provincia: string;
     codigo: integer;
     alfabetizados: integer;
     encuestados: integer;
  end;
  
  maestro = file of reg_maestro;
  detalle = file of reg_detalle;

procedure crearMaestro(var mae: maestro);
var
  txt: text;
  m: reg_maestro;
begin
  rewrite(mae);
  assign(txt, 'maestro.txt');
  reset(txt);
  while (not EOF(txt)) do begin
     with m do begin
       readln(txt, alfabetizados, encuestados, provincia);
       write(mae, m);
     end;
  end;
  close(mae);
  close(txt);
  writeln('Archivo maestro creado');
end;

procedure crearDetalle(var det: detalle; nombreTxt: string);
var
  txt: text;
  d: reg_detalle;
begin
  rewrite(det);
  assign(txt, nombreTxt);
  reset(txt);
  while (not EOF(txt)) do begin
     with d do begin
       readln(txt, codigo, alfabetizados, encuestados, provincia);
       write(det, d);
     end;
  end;
  close(det);
  close(txt);
  writeln('Archivo detalle creado');
end;
  
procedure leer(var archivo: detalle; var dato: reg_detalle);
begin
  if (not(EOF(archivo))) then
     read (archivo, dato)
  else
     dato.provincia:= valoralto;
end;

procedure minimo(var det1, det2: detalle; var r1, r2, min: reg_detalle);
begin
  if (r1.provincia <= r2.provincia) then begin
     min:= r1;
     leer(det1, r1);
  end
  else begin
     min:= r2;
     leer(det2, r2);
  end;
end;

procedure actualizarMaestro(var mae: maestro; var det1, det2: detalle);
var
  regD1, regD2, min: reg_detalle;
  regM: reg_maestro;
  actual: string;
  totalAlf, totalEnc: integer;
begin
  reset(mae);
  reset(det1);
  reset(det2);
  leer(det1, regD1);
  leer(det2, regD2);
  minimo(det1, det2, regD1, regD2, min);
  while (min.provincia <> valoralto) do begin
     actual:= min.provincia;
     totalAlf:= 0;
     totalEnc:= 0;
     while (actual = min.provincia) do begin
        totalAlf:= totalAlf + min.alfabetizados;
        totalEnc:= totalEnc + min.encuestados;
        minimo(det1, det2, regD1, regD2, min);
     end;
     read(mae, regM);
     while (regM.provincia <> actual) do
        read(mae, regM);
     regM.alfabetizados := regM.alfabetizados + totalAlf;
     regM.encuestados := regM.encuestados + totalEnc;
     seek(mae, filepos(mae) - 1);
     write(mae, regM);
  end;
  writeln('Archivo maestro actualizado');
  close(mae);
  close(det1);
  close(det2);
end;

procedure imprimirMaestro(var mae: maestro);
var
  m: reg_maestro;
begin
  reset(mae);
  while (not EOF(mae)) do begin
     read(mae, m);
     writeln(m.provincia, ' - Cantidad de personas alfabetizadas: ', m.alfabetizados, ' Total de encuestados : ', m.encuestados);
  end;
  close(mae);
end;

var
  mae: maestro;
  det1, det2: detalle;
begin
  assign(mae, 'maestro.dat');
  assign(det1, 'detalle1.dat');
  assign(det2, 'detalle2.dat');
  crearMaestro(mae);
  crearDetalle(det1, 'detalle1.txt');
  crearDetalle(det2, 'detalle2.txt');
  actualizarMaestro(mae, det1, det2);
  imprimirMaestro(mae);
end.
