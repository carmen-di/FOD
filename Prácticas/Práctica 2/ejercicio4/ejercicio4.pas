program ej4;
const
  valoralto = 9999;
  dimF = 3; // debería ser 30
type
  producto = record
     codigo: integer;
     nombre: string;
     descripcion: string;
     stock: integer;
     stockMin: integer;
     precio: real;
  end;
  
  venta = record
     codigo: integer;
     cantVendida: integer;
  end;
  
  maestro = file of producto;
  detalle = file of venta;
  
  vdetalles = array[1..dimF] of detalle;
  vregistros = array[1..dimF] of venta;

procedure crearMaestro(var mae: maestro);
var
  txt: text;
  p: producto;
  nombre: string;
begin
  assign(txt, 'productos.txt');
  reset(txt);
  write('Ingrese el nombre del archivo maestro: ');
  readln(nombre);
  assign(mae, nombre);
  rewrite(mae);
  while(not EOF(txt)) do begin
     with p do begin
        readln(txt, codigo, stock, stockMin, precio, nombre);
        readln(txt, descripcion);
        write(mae, p);
     end;
  end;
  writeln('Archivo binario maestro creado');
  close(txt);
  close(mae);
end;

procedure crearUnSoloDetalle(var det: detalle);
var
  carga: text;
  nombre: string;
  v: venta;
begin
  write('Ingrese el archivo detalle: ');
  readln(nombre);
  assign(carga, nombre);
  reset(carga);
  write('Ingrese el nombre del archivo detalle: ');
  readln(nombre);
  assign(det, nombre);
  rewrite(det);
  while(not EOF(carga)) do begin
     with v do begin
        readln(carga, codigo, cantVendida);
        write(det, v);
     end;
  end;
  writeln('Archivo binario detalle creado');
  close(det);
  close(carga);
end;

procedure crearDetalles(var v: vdetalles);
var
  i: integer;
begin
  for i:= 1 to dimF do
     crearUnSoloDetalle(v[i]);
end;

procedure leer(var archivo: detalle; var dato: venta);
begin
  if (not (EOF(archivo))) then
     read (archivo, dato)
  else
     dato.codigo:= valoralto;
end;

procedure minimo(var v: vdetalles; var vreg: vregistros; var min: venta);
var
  i, pos: integer;
begin
  min.codigo:= valoralto;
  for i:= 1 to dimF do begin
     if (vreg[i].codigo < min.codigo) then begin
        min:= vreg[i];
        pos:= i; 
     end;
  end;
  if (min.codigo <> valoralto) then
     leer(v[pos], vreg[pos]);
end;

procedure actualizarMaestro(var mae: maestro; var v: vdetalles);
var
  min: venta;
  p: producto;
  vreg: vregistros;
  actual, total, i: integer;
begin
  reset(mae);
  for i := 1 to dimF do begin
     reset(v[i]);
     leer(v[i], vreg[i]);
  end;
  minimo(v, vreg, min);
  while (min.codigo <> valoralto) do begin
     actual:= min.codigo;
     total:= 0;
     while (min.codigo = actual) do begin
        total := total + min.cantVendida;
        minimo(v, vreg, min);
     end;
     read(mae, p);
     while (p.codigo <> actual) do
        read(mae, p);
     p.stock := p.stock - total;
     seek(mae, filepos(mae) - 1);
     write(mae, p);
  end;
  writeln('Archivo maestro actualizado');
  close(mae);
  for i := 1 to dimF do
    close(v[i]);
end;

procedure exportarStockMinimo(var mae: maestro);
var
  txt: text;
  p: producto;
begin
  assign(txt, 'stock_minimo.txt');
  rewrite(txt);
  reset(mae);
  while (not EOF(mae)) do begin
     read(mae, p);
     if (p.stock < p.stockMin) then
        with p do
           writeln(txt, 'Codigo: ', codigo, ' Precio: ', precio:0:2, ' Stock: ', stock, ' Stock minimo: ', stockMin, ' Nombre: ', nombre);
  end;
  writeln('Archivo exportado correctamente');
  close(mae);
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

var
  mae: maestro;
  v: vdetalles;
begin
  crearMaestro(mae);
  crearDetalles(v);
  actualizarMaestro(mae, v);
  exportarStockMinimo(mae);
  imprimirMaestro(mae);
end.
