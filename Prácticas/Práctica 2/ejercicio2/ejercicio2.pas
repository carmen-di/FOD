program ej2;
const
  valoralto = 9999;
type
  producto = record
     codigo: integer;
     nombre: string;
     precio: real;
     stock: integer;
     stockMin: integer;
  end;
  
  venta = record
     codigo: integer;
     cantVendida: integer;
  end;
  
  maestro = file of producto;
  detalle = file of venta;

procedure leer(var archivo: detalle; var dato: venta);
begin
  if (not(EOF(archivo))) then
     read (archivo, dato)
  else
     dato.codigo:= valoralto;
end;

procedure actualizarMaestro(var mae: maestro; var det: detalle);
var
  p: producto;
  v: venta;
  actual, total: integer;
begin
  reset(mae);
  reset(det);
  read(mae, p);  //leo maestro
  leer(det, v);  //leo detalle
  while (v.codigo <> valoralto) do begin
     actual:= v.codigo;
     total:= 0;
     while (actual = v.codigo) do begin
        total:= total + v.cantVendida;
        leer(det, v);
     end;
     while (p.codigo <> actual) do
        read(mae, p);
     p.stock:= p.stock - total;
     seek(mae, filepos(mae)-1);
     write(mae, p);
     if (not EOF(mae)) then
        read(mae, p);
  end;
  writeln('Archivo maestro actualizado');
  close(det);
  close(mae);
end;

procedure exportarArchivo(var arc_maestro: maestro);
var
  txt: text;
  p: producto;
begin
  assign(txt, 'stock_minimo.txt');
  rewrite(txt);
  reset(arc_maestro);
  while (not EOF(arc_maestro)) do begin
     read(arc_maestro, p);
     if (p.stock < p.stockMin) then
        with p do
           writeln(txt, 'Codigo: ', codigo, ' Precio: ', precio:0:2, ' Stock: ', stock, ' Stock minimo: ', stockMin, ' Nombre: ', nombre);
  end;
  writeln('Archivo exportado correctamente');
  close(arc_maestro);
  close(txt);
end;

procedure imprimirMaestro(var mae: maestro);
var
  p: producto;
begin
  reset(mae);
  writeln('Productos: ');
  while (not EOF(mae)) do begin
     read(mae, p);
     writeln('Codigo del producto: ', p.codigo);
     writeln('Nombre: ', p.nombre);
	 writeln('Precio: $', p.precio:0:2);
	 writeln('Stock: ', p.stock);
	 writeln('Stock minimo: ', p.stockMin);
  end;
  close(mae);
end;

procedure menu(var arc_maestro: maestro; var arc_detalle: detalle);
var
  opcion: integer;
begin
  writeln('Seleccione una opcion: ');
  writeln('1 - Actualizar archivo maestro');
  writeln('2 - Exportar a un arhcivo de texto aquellos productos con un stock menor al minimo');
  writeln('3 - Imprimir archivo maestro');
  writeln('4 - Salir y terminar la ejecucion del programa');
  readln(opcion);
  while (opcion <> 4) do begin
     case opcion of
         1: actualizarMaestro(arc_maestro, arc_detalle);
         2: exportarArchivo(arc_maestro);
         3: imprimirMaestro(arc_maestro);
     else
         writeln('Opción inválida');
     end;
     writeln;
	 writeln('Seleccione una opción: ');
     writeln('1 - Actualizar archivo maestro');
     writeln('2 - Exportar a un arhcivo de texto aquellos productos con un stock menor al minimo');
     writeln('3 - Imprimir archivo maestro');
     writeln('4 - Salir y terminar la ejecucion del programa');
     readln(opcion);
  end;
end; 


var
  mae: maestro; 
  det: detalle;
begin
  assign(mae, 'maestro.dat');
  assign(det, 'detalle.dat');
  //crearMaestro(mae);  se dispone
  //crearDetalle(det);  se dispone
  menu(mae, det);
end.
