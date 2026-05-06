program ej1;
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

procedure crearMaestro(var mae: maestro; var carga: text);
var
  p: producto;
  nombre: string;
begin
  reset(carga);
  nombre:= 'maestro';
  assign(mae, nombre);
  rewrite(mae);
  while (not EOF(carga)) do begin
     with p do begin
        readln(carga, codigo, precio, stock, stockMin, nombre);
        write(mae, p);
     end;
  end;
  writeln('Archivo binario maestro creado');
  close(mae);
  close(carga);
end;

procedure crearDetalle(var det: detalle; var carga: text);
var
  v: venta;
  nombre: string;
begin
  reset(carga);
  nombre:= 'detalle';
  assign(det, nombre);
  rewrite(det);
  while (not EOF(carga)) do begin
     with v do begin
        readln(carga, codigo, cantVendida);
        write(det, v);
     end;
  end;
  writeln('Archivo binario detalle creado');
  close(det);
  close(carga);
end;

procedure actualizarMaestro(var mae: maestro; var det: detalle);
var
  p: producto;
  v: venta;
  actual: integer;
begin
  reset(mae);
  while (not EOF(mae)) do begin
     read(mae, p);
     actual:= 0;
     reset(det);
     while (not EOF(det)) do begin
        read(det, v);
        if (v.codigo = p.codigo) then
           actual:= actual + v.cantVendida;
     end;
     if (actual > 0) then begin
        p.stock:= p.stock - actual;
        seek(mae, filepos(mae) - 1);
        write(mae, p);
     end;
  end;
  writeln('Archivo maestro actualizado');
  close(det);
  close(mae);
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
  det: detalle;
  cargaMae, cargaDet: text;
begin
  assign(cargaMae, 'maestro.txt');
  assign(cargaDet, 'detalle.txt');
  crearMaestro(mae, cargaMae);
  crearDetalle(det, cargaDet);
  imprimirMaestro(mae);
  actualizarMaestro(mae, det);
  writeln();
  writeln('Maestro actualizado');
  imprimirMaestro(mae);
end.
