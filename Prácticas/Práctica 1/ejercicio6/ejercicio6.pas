program ej6;
type
  celular = record
     codigo: integer;
     nombre: string;
     descripcion: string;
     marca: string;
     precio: real;
     stockMin: integer;
     stock: integer;
  end;
  
  archivo = file of celular;

procedure imprimirCelular(c: celular);
begin
  writeln('Codigo: ', c.codigo);
  writeln('Nombre: ', c.nombre, ' Descripcion: ', c.descripcion, ' Marca: ', c.marca);
  writeln('Precio: ', c.precio:0:2);
  writeln('Stock minimo: ', c.stockMin, ' - Stock disponible: ', c.stock);
  writeln('--------------------------------------');
end;

procedure crearArchivo(var arc: archivo);
var
  arc_texto: text;
  c: celular;
begin
  assign(arc_texto, 'celulares.txt');
  reset(arc_texto);
  rewrite(arc);
  while (not EOF(arc_texto)) do begin
     with c do begin
        readln(arc_texto, codigo, precio, marca);
        readln(arc_texto, stock, c.stockMin, descripcion);
        readln(arc_texto, nombre);
        write(arc, c);
     end;
  end;
  writeln('Archivo binario cargado');
  close(arc);
  close(arc_texto);
end;

// inciso b)
procedure celularesStockMenor(var arc: archivo);
var
  c: celular;
begin
  reset(arc);
  while (not EOF(arc)) do begin
     read(arc, c);
     if (c.stock < c.stockMin) then
       imprimirCelular(c);
  end;
  close(arc);
end;

// inciso c)
procedure buscarPorDescripcion(var arc: archivo);
var
  c: celular;
  buscar: string;
begin
  reset(arc);
  write('Ingrese un descripcion: ');
  readln(buscar);
  while (not EOF(arc)) do begin
     read(arc, c);
     if (c.descripcion = buscar) then
       imprimirCelular(c);
  end;
  close(arc);
end;

// inciso d)
procedure exportarArchivo(var arc: archivo);
var
  txt: text;
  c: celular;
begin
  assign(txt, 'celulares.txt');
  reset(arc);
  rewrite(txt);
  while (not EOF(arc)) do begin
     read(arc, c);
     with c do begin
        writeln(txt, codigo, ' ', precio:0:2, ' ', marca);
        writeln(txt, stock, ' ', stockMin, ' ', descripcion);
        writeln(txt, nombre);
    end;
  end;
  writeln('Archivo exportado correctamente');
  close(arc);
  close(txt);
end;

// Ejercicio 6
procedure leerCelular(var c: celular);
begin
  write('Ingrese el codigo del celular: ');
  readln(c.codigo);
  if (c.codigo <> 0) then begin
     write('Nombre: ');
     readln(c.nombre);
     write('Descripcion: ');
     readln(c.descripcion);
     write('Marca: ');
     readln(c.marca);
     write('Precio: ');
     readln(c.precio);
     write('Stock minimo: ');
     readln(c.stockMin);
     write('Stock disponible: ');
     readln(c.stock);
  end;
end;

// inciso a)
procedure agregarCelular(var arc: archivo);
var
  c: celular;
begin
  reset(arc);
  leerCelular(c);
  seek(arc, filesize(arc));
  while (c.codigo <> 0) do begin
	 write(arc, c); 
	 leerCelular(c); 
  end; 
  close(arc); 
end;

// inciso b)
procedure modificarStock(var arc: archivo);
var
  c: celular;
  nombre: string;
  stock: integer;
  encontre: boolean;
begin
  reset(arc);
  writeln('Ingrese el nombre del celular: ');
  readln(nombre);
  encontre:= false;
  while (not EOF(arc)) and (not encontre) do begin
     read(arc, c);
     if (c.nombre = nombre) then begin
       encontre:= true;
       write('Ingrese el nuevo stock del celular: ');
       readln(stock);
       c.stock:= stock;
       seek(arc, filePos(arc) - 1);
       write(arc, c);
     end;
  end;
  if (encontre) then
     writeln('El stock del celular se modifico correctamente')
  else
     writeln('No se encontro un celular con ese nombre');
  close(arc);
end;

// inciso c)
procedure exportarArchivoSinStock(var arc: archivo);
var
  c: celular;
  sinstock: text;
begin
  assign(sinstock, 'SinStock.txt');
  reset(arc);
  rewrite(sinstock);
  while (not EOF(arc)) do begin
     read(arc, c);
     if (c.stock = 0) then begin
        with c do begin 
           writeln(sinstock, codigo, ' ', precio:0:2, ' ', marca);
           writeln(sinstock, stock, ' ', stockMin, ' ', descripcion);
           writeln(sinstock, nombre);
        end;
     end;
  end;
  close(arc);
  close(sinstock);
end;

procedure menu(var arc: archivo);
var
  opcion: integer;
begin
  writeln('Seleccione una opcion: ');
  writeln('1 - Crear archivo');
  writeln('2 - Listar los celulares con un stock menor al minimo');
  writeln('3 - Listar los celulares cuya descripcion contenga una cadena');
  writeln('4 - Exportar el archivo creado a un texto celulares.txt');
  writeln('5 - Agregar uno o mas celulares');
  writeln('6 - Modificar el stock de un celular');
  writeln('7 - Exportar a a una archivo de texto SinStock.txt aquellos celulares sin stock');
  writeln('8 - Salir y terminar la ejecucion del programa');
  readln(opcion);
  while (opcion <> 8) do begin
     case opcion of
         1: crearArchivo(arc);
         2: celularesStockMenor(arc);
         3: buscarPorDescripcion(arc);
         4: exportarArchivo(arc);
         5: agregarCelular(arc);
         6: modificarStock(arc);
         7: exportarArchivoSinStock(arc);
     else
         writeln('Opción inválida');
     end;
     writeln;
	 writeln('Seleccione una opción: ');
     writeln('1 - Crear archivo');
     writeln('2 - Listar celulares con un stock menor al minimo');
     writeln('3 - Listar los celulares cuya descripcion contenga una cadena');
     writeln('4 - Exportar el archivo creado a un texto celulares.txt');
     writeln('5 - Agregar uno o mas celulares');
     writeln('6 - Modificar el stock de un celular');
     writeln('7 - Exportar a a una archivo de texto SinStock.txt aquellos celulares sin stock');
     writeln('8 - Salir y terminar la ejecucion del programa');
     readln(opcion);
  end;
end;

var
  nombre: string;
  arc_celulares: archivo;
begin
  write('Ingrese el nombre del archivo binario: ');
  readln(nombre);
  assign(arc_celulares, nombre);
  menu(arc_celulares);
end.
