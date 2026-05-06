program ej5;
type
  prenda = record
     cod_prenda: integer;
	 descripcion: string;
	 colores: string;
	 tipo_prenda: string;
	 stock: integer;
	 precio_unitario: real;
  end;
  
  maestro = file of prenda;
  detalle = file of integer;
  
procedure crearMaestro(var mae: maestro);
var
  p: prenda;
  txt: text;
begin
  assign(txt, 'maestro.txt');
  reset(txt);
  assign(mae, 'maestro');
  rewrite(mae);
  while (not EOF(txt)) do begin
     with p do begin
        readln(txt, cod_prenda, stock, precio_unitario, descripcion);
        readln(txt, tipo_prenda);
        readln(txt, colores);
        write(mae, p);
     end;
  end;
  writeln('Archivo binario maestro creado');
  close(mae);
  close(txt);
end;

procedure crearDetalle(var det: detalle);
var
  carga: text;
  codigo: integer;
begin
  assign(carga, 'detalle.txt');
  reset(carga);
  assign(det, 'detalle');
  rewrite(det);
  while (not EOF(carga)) do begin
     readln(carga, codigo);
     write(det, codigo);
  end;
  writeln('Archivo binario detalle creado');
  close(det);
  close(carga);
end;

procedure bajaLogica(var mae: maestro; var det: detalle);
var
  p: prenda;
  codigo: integer;
  encontre: boolean;
begin
  reset(mae);
  reset(det);
  while (not EOF(det)) do begin
     read(det, codigo);
     seek(mae, 0);  // reiniciamos la busqueda en el maestro
     encontre:= false;
     while (not EOF(mae)) and (not encontre) do begin
      read(mae, p);
      if (p.cod_prenda = codigo) then begin
         encontre:= true;
         p.stock := -1;  // marca de baja lógica
         seek(mae, filepos(mae) - 1); // volvemos un lugar atras para sobreescribir
         write(mae, p);
      end;
    end;
  end;
  close(mae);
  close(det);
end;

procedure efectivizarBajas(var mae, aux: maestro);
var
  p: prenda;
begin
  reset(mae);
  assign(aux, 'auxiliar');
  rewrite(aux);
  while (not EOF(mae)) do begin
     read(mae, p);
     if (p.stock >= 0) then
        write(aux, p);
  end;
  close(mae);
  close(aux);
  erase(mae);
  rename(aux, 'maestro');
  writeln('Compactacion completada.');
end;

procedure imprimirMaestro(var mae : maestro);
var
  p: prenda;
begin
  reset(mae);
  while (not EOF(mae)) do begin
	 read(mae, p);
	 if (p.cod_prenda < 0)then
		writeln('Espacio disponible')
	 else
		writeln('Codigo: ', p.cod_prenda, ' Descripcion: ', p.descripcion, ' Stock: ', p.stock, ' Precio: ', p.precio_unitario:0:2);
  end;
  close(mae);
end;

var
  mae, newmae: maestro;
  det: detalle;
begin
  crearMaestro(mae);
  crearDetalle(det);
  writeln('Archivo original');
  imprimirMaestro(mae);
  bajaLogica(mae, det);
  efectivizarBajas(mae, newmae);
  writeln('Archivo nuevo');
  imprimirMaestro(newmae);
end.
