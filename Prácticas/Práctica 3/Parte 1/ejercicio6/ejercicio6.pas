program ej6;
type
  ave = record
     codigo: integer;
     nombre: string;
     familia: string;
     descripcion: string;
     zonaGeografica: string;
  end;
  
  archivo = file of ave;

procedure leerAve(var a: ave);
begin
  write('Ingrese el codigo de especie: ');
  readln(a.codigo);
  if (a.codigo <> -1) then begin
     write('Nombre de la especie: ');
     readln(a.nombre);
     write('Familia: ');
     readln(a.familia);
     write('Descripcion: ');
     readln(a.descripcion);
     write('Zona geografica: ');
     readln(a.zonaGeografica);
     writeln();
  end;
end;
procedure crearArchivo(var arc: archivo);
var
  a: ave;
begin
  assign(arc, 'maestro');
  rewrite(arc);
  leerAve(a);
  while(a.codigo <> -1) do begin
     write(arc, a);
     leerAve(a);
  end;
  close(arc);
end;

procedure imprimirAves(var arc: archivo);
var
  a: ave;
begin
  reset(arc);
  while (not EOF(arc)) do begin
     read(arc, a);
     writeln('-----------------------------');
     writeln('Codigo de especie: ', a.codigo);
     writeln('Nombre: ', a.nombre);
     writeln('Familia: ', a.familia);
     writeln('Descripcion: ', a.descripcion);
	 writeln('Zona geografica', a.zonaGeografica);
	 writeln();
  end;
  close(arc);
end;

procedure bajaLogica(var arc: archivo);
var
  a: ave;
  codigo: integer;
  encontre: boolean;
begin
  write('Ingrese el codigo de la especie a eliminar: ');
  readln(codigo);
  reset(arc);
  encontre:= false;
  while (not EOF(arc)) and (not encontre) do begin
     read(arc, a);
     if (a.codigo = codigo) then begin
       encontre:= true;
       a.codigo:= -1; // Marca de borrado lógico
       seek(arc, filepos(arc) - 1);
       write(arc, a);
     end;
  end;
  if (encontre) then
     writeln('Ave marcada como borrada')
  else
     writeln('No se encontro un ave con ese codigo');
  close(arc);
end;

procedure bajaFisica(var arc: archivo);
var
  a, ult: ave;
  pos: integer;
begin
  reset(arc);
  while (not EOF(arc)) do begin
     read(arc, a);
     if (a.codigo = -1) then begin
       pos:= filepos(arc) - 1;
	   seek(arc, filesize(arc) - 1);
       read(arc, ult); 
       seek(arc, pos); // Sobreescribo el registro a borrar con el útlimo
       write(arc, ult);
       seek(arc, filesize(arc) - 1);
       truncate(arc);
       seek(arc, pos); // volver a la posición para revisar el nuevo registro}
     end;
  end;
  writeln('Especies eliminadas correctamente');
  close(arc);
end;

procedure truncadoUnicaVez(var arc: archivo);
var
  a, ult: ave;
  pos, tam: integer;
begin
  reset(arc);
  tam:= filesize(arc);
  pos:= 0;
  while (pos < tam) do begin
     seek(arc, pos);
     read(arc, a);
     if (a.codigo = -1) then begin
        tam:= tam - 1;
        seek(arc, tam);
        read(arc, ult);
        seek(arc, pos);
        write(arc, ult);
     end
     else
        pos:= pos + 1;
  end;
  seek(arc, tam);
  truncate(arc);
  close(arc);
end;

var
  arc: archivo;
begin
  crearArchivo(arc);
  imprimirAves(arc);
  bajaLogica(arc);
  imprimirAves(arc);
  bajaFisica(arc);
  writeln('Archivo compactado');
  imprimirAves(arc);
  truncadoUnicaVez(arc);
  imprimirAves(arc);
end.
