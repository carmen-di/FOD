program ej2;
type
  producto = record
     codigo: integer;
     nombre: string;
     descripcion: string;
     precio: real;
     stock: integer;
  end;
  
  productos = file of producto;

procedure leerProducto(var p: producto);
begin
  write('Ingrese el codigo del producto: ');
  readln(p.codigo);
  if (p.codigo <> 0) then begin
     write('Nombre del producto: ');
     readln(p.nombre);
     write('Descripcion: ');
     readln(p.descripcion);
     write('Precio: ');
     readln(p.precio);
     write('Stock disponible: ');
     readln(p.stock);
     writeln();
  end;
end;

procedure agregarProductos(var arc: productos);
var
  p: producto;
begin
  leerProducto(p);
  while (p.codigo <> 0) do begin
     write(arc, p);
     leerProducto(p);
  end;
  close(arc);
end;

procedure imprimirProductos(var arc: productos);
var
  p: producto;
begin
  reset(arc);
  while (not EOF(arc)) do begin
     read(arc, p);
     writeln('Codigo del producto: ', p.codigo);
     writeln('Nombre: ', p.nombre);
     writeln('Descripcion: ', p.descripcion);
	 writeln('Precio: $', p.precio:0:2);
	 writeln('Stock: ', p.stock);
  end;
  close(arc);
end;

procedure eliminarProductos(var arc: productos);
var
  p: producto;
begin
  reset(arc);
  while (not EOF(arc)) do begin
     read(arc, p);
     if (p.stock = 0) then begin
        p.nombre:= '@' + p.nombre;
        seek(arc, filepos(arc) - 1);
        write(arc, p);
     end;
  end;
  writeln('Productos eliminados correctamente');
end;

var
  nombre: string;
  arc_productos: productos;
begin
  write('Ingrese el nombre del archivo: ');
  readln(nombre);
  assign(arc_productos, nombre);
  rewrite(arc_productos);
  agregarProductos(arc_productos);
  eliminarProductos(arc_productos);
  imprimirProductos(arc_productos);
end.
