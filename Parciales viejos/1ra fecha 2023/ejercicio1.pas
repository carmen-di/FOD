program parcial2023;
type
  cadena30 = string[30];
  producto = record
     codigo: integer;
     nombre: cadena30;
     descripcion: cadena30;
     precioCompra: real;
     precioVenta: real;
     ubicacion: cadena30;
  end;
  
  archivo = file of producto;

procedure leerProducto(var p: producto);
begin
  write('Ingrese el codigo de producto: ');
  readln(p.codigo);
  if (p.codigo <> -1) then begin
     write('Nombre del producto: ');  
	 readln(p.nombre);
	 write('Descripcion: ');
	 readln(p.descripcion);
	 write('Precio de compra: ');
	 readln(p.precioCompra);
	 write('Precio de venta: ');
	 readln(p.precioVenta);
	 write('Ubicacion del producto');
	 readln(p.ubicacion);
  end;
end;

// funcion que verifica si existe un producto en el archivo, en el parcial se dispone
function existeProducto(var arc: archivo; codigo: integer) : boolean;
var 
  p: producto;
  ok: boolean;
begin
  ok:= false;
  reset(arc);
  while ((not EOF(arc)) and (not ok)) do begin    
     read(arc, p);
     if (p.codigo = codigo)then
        ok:= true;
  end;
  existeProducto:= ok;
  close(arc);
end;

procedure AgregarProducto(var arc: archivo);
var 
  p, cabecera, libre: producto;
  pos: integer;
begin
  leerProducto(p);
  if (existeProducto(arc, p.codigo)) then
     writeln('Esta distribución ya existe')
  else begin
     reset(arc);
     read(arc, cabecera);
     if (cabecera.codigo = 0) then begin
        seek(arc, filesize(arc));  // agrego al final
        write(arc, p);
     end
     else begin
        pos:= cabecera.codigo * -1; // Hay espacio libre → reutilizo
		seek(arc, pos);
        read(arc, libre); // leo el siguiente libre
        seek(arc, pos);
        write(arc, p); // escribo el nuevo dato 
        cabecera.codigo:= libre.codigo; // actualizo cabecera
        seek(arc, 0);
        write(arc, cabecera);
     end;
     writeln('Alta realizada correctamente');
     close(arc);
  end;
end;

procedure QuitarProducto(var arc: archivo);
var
  pos, codigo: integer;
  cabecera, p: producto;
begin
  write('Ingrese el codigo del producto que desea quitar: ');
  readln(codigo);
  if (existeProducto(arc, codigo)) then begin
     reset(arc);
     read(arc, cabecera);  // leo cabecera
     read(arc, p);
     while (p.codigo <> codigo) do
        read(arc, p);
     pos:= filepos(arc) - 1;  // guardo posición del producto a eliminar
     // El nodo liberado apunta al anterior primer libre
     p.codigo:= cabecera.codigo;
     seek(arc, pos);
     write(arc, p);  // escribo el nodo libre con el puntero al siguiente libre
     // La cabecera ahora apunta al nodo recién liberado
     cabecera.codigo:= pos * -1;
     seek(arc, 0);
     write(arc, cabecera);
     close(arc);
     writeln('Producto eliminado correctamente');
  end
  else
    writeln('El producto no existe');
end;

var
  arc: archivo;
begin
  assign(arc, 'productos');
  AgregarProducto(arc);
  QuitarProducto(arc);
end.
