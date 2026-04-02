program ej5;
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

procedure menu(var arc: archivo);
var
  opcion: integer;
begin
  writeln('Seleccione una opcion: ');
  writeln('1 - Crear archivo');
  writeln('2 - Listar los celulares con un stock menor al minimo');
  writeln('3 - Listar los celulares cuya descripcion contenga una cadena');
  writeln('4 - Exportar el archivo creado a un texto celulares.txt');
  writeln('5 - Salir y terminar la ejecucion del programa');
  readln(opcion);
  while (opcion <> 5) do begin
     case opcion of
         1: crearArchivo(arc);
         2: celularesStockMenor(arc);
         3: buscarPorDescripcion(arc);
         4: exportarArchivo(arc);
     else
         writeln('Opción inválida');
     end;
     writeln;
	 writeln('Seleccione una opción: ');
     writeln('1 - Crear archivo');
     writeln('2 - Listar celulares con un stock menor al minimo');
     writeln('3 - Listar los celulares cuya descripcion contenga una cadena');
     writeln('4 - Exportar el archivo creado a un texto celulares.txt');
     writeln('5 - Salir y terminar la ejecucion del programa');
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
