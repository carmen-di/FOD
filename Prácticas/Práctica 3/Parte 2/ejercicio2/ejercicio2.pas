program ej2;
type
  mesa = record
     codLocalidad: integer;
     numero: integer;
     cantVotos: integer;
  end;
  
  archivo = file of mesa;

procedure crearArchivo(var arc: archivo);
var
  txt: text;
  m: mesa;
  nombre: string;
begin
  assign(txt, 'mesa.txt');
  reset(txt);
  write('Ingrese el nombre del archivo: ');
  readln(nombre);
  assign(arc, nombre);
  rewrite(arc);
  while (not EOF(txt)) do begin
     with m do begin
        readln(txt, codLocalidad, numero, cantVotos);
        write(arc, m);
     end;
  end;
  writeln('Archivo binario maestro creado');
  close(txt);
  close(arc);
end;

procedure procesar(var mae: archivo; var aux: archivo; var cantTotal: integer);
var
  m, actual: mesa;
  encontre: boolean;
begin
  reset(mae);
  assign(aux, 'archivo_auxiliar');
  rewrite(aux);
  cantTotal:= 0;
  while (not EOF(mae)) do begin
     read(mae, m);
     encontre := false;
     seek(aux, 0);
     while (not EOF(aux)) and (not encontre) do begin
        read(aux, actual);
        if (actual.codLocalidad = m.codLocalidad) then
           encontre:= true;
     end;
     if (encontre) then begin
        actual.cantVotos:= actual.cantVotos + m.cantVotos;
        seek(aux, filepos(aux) - 1);
        write(aux, actual);
     end
     else 
        write(aux, m);
     cantTotal:= cantTotal + m.cantVotos;
  end;
  
  close(mae);
  close(aux);
end;

procedure imprimirArchivo(var arc: archivo; cantTotal: integer);
var
  m: mesa;
begin
  reset(arc);
  writeln('Codigo de Localidad          Total de Votos');
  while (not EOF(arc)) do begin
	 read(arc, m);
     writeln(m.codLocalidad, '                                ', m.cantVotos);
  end;
  writeln('Total de votos: ', cantTotal);
  close(arc);
end;

var
  arc, aux: archivo;
  cantTotal: integer;
begin
  crearArchivo(arc);
  procesar(arc, aux, cantTotal);
  imprimirArchivo(arc, cantTotal);
end.
