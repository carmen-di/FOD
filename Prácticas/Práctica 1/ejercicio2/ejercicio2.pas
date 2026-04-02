program ej2;
type
  archivo = file of integer;

procedure procesarArchivo(var arc: archivo; var cant: integer; var promedio: real);
var
  numero, suma: integer;
begin
  suma:= 0;
  while (not EOF(arc)) do begin
     read(arc, numero);
     writeln(numero);
     if (numero < 15000) then
       cant:= cant + 1;
     suma:= suma + numero;
  end;
  promedio:= suma / filesize(arc);
  close(arc);
end; 

var
  nombre: string;
  arc_enteros: archivo;
  cantidad: integer;
  promedio: real;
begin
  write('Ingrese el nombre del archivo: ');
  readln(nombre);
  assign(arc_enteros, nombre);
  reset(arc_enteros);
  cantidad:= 0;
  procesarArchivo(arc_enteros, cantidad, promedio);
  writeln('Cantidad de numeros menores a 15000: ', cantidad);
  writeln('Promedio de los numeros ingresados: ', promedio:0:2);
end.
