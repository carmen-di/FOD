program ej1;
type
  archivo = file of integer;

procedure agregarNumeros(var arc: archivo);
var
  num: integer;
begin
  write('Ingrese un numero: ');
  readln(num);
  while (num <> 30000) do begin
     write(arc, num);
     write('Ingrese un numero: ');
	 readln(num);
  end;
  close(arc);
end;

var
  nombre: string;
  arc_enteros: archivo;
begin
  write('Ingrese el nombre del archivo: ');
  readln(nombre);
  assign(arc_enteros, nombre);
  rewrite(arc_enteros);
  agregarNumeros(arc_enteros);
end.
