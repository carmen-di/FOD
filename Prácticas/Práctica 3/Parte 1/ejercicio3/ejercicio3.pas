program ej3;
type
  libro = record
     codigo: integer;
     genero: string;
     titulo: string;
     autor: string;
     cantPaginas: integer;
     precio: real;
  end;

  archivo = file of libro;
  
procedure leerLibro(var l: libro);
begin
  write('Ingrese el codigo del libro: ');
  readln(l.codigo);
  if (l.codigo <> -1) then begin
     write('Genero: ');
     readln(l.genero);
     write('Titulo: ');
     readln(l.titulo);
     write('Autor: ');
     readln(l.autor);
     write('Cantidad de paginas: ');
     readln(l.cantPaginas);
     write('Precio: ');
     readln(l.precio);
     writeln();
  end;
end;

procedure crearArchivo(var arc: archivo);
var
  l: libro;
  nombre: string;
begin
  write('Ingrese el nombre del archivo: ');
  readln(nombre);
  assign(arc, nombre);
  rewrite(arc);
  l.codigo:= 0; // no hay libres
  write(arc, l);
  leerLibro(l);
  while (l.codigo <> -1) do begin
     write(arc, l);
     leerLibro(l);
  end;
  close(arc);
end;

// inciso b i)
procedure altaLibro(var arc: archivo);
var
  cabecera, l: libro;
  pos: integer;
begin
  reset(arc);
  read(arc, cabecera);
  leerLibro(l);
  if (cabecera.codigo < 0) then begin
    // Hay espacio libre
    pos:= cabecera.codigo * -1;
    // ir al registro libre
    seek(arc, pos);
    read(arc, cabecera);
    // actualiza la cabecera con el siguiente espacio libre
    seek(arc, 0);
    write(arc, cabecera);
    // Guarda el nuevo libro en la posición libre
    seek(arc, pos);
    write(arc, l);
  end
  else begin
    // Si no hay espacio libre, agregar al final
    seek(arc, filesize(arc));
    write(arc, l);
  end;
  close(arc);
end;

// inciso b ii)
procedure modificarLibro(var arc: archivo);
var
  l: libro;
  codigo: integer;
  encontre: boolean;
begin
  reset(arc);
  writeln('Ingrese el codigo del libro a modificar: ');
  readln(codigo);
  encontre:= false;
  while (not EOF(arc)) and (not encontre) do begin
     read(arc, l);
     if (l.codigo = codigo) then begin
         encontre:= true;
         writeln('Ingrese los nuevos datos:');
		 write('Genero: '); readln(l.genero);
		 write('Titulo: '); readln(l.titulo);
		 write('Autor: '); readln(l.autor);
		 write('Paginas: '); readln(l.cantPaginas);
		 write('Precio: '); readln(l.precio);
		 seek(arc, filePos(arc) - 1);
         write(arc, l);
     end;
  end;
  if (encontre) then
     writeln('Los datos del libro se modificaron correctamente')
  else
     writeln('No se encontro un libro con ese codigo');
  close(arc);
end;

// inciso b iii)
procedure eliminarLibro(var arc: archivo);
var
  cabecera, l: libro;
  codigo, pos: integer;
  encontre: boolean;
begin
  reset(arc);
  write('Ingrese el codigo del libro a eliminar: ');
  readln(codigo);
  encontre:= false;
  while (not EOF(arc)) and (not encontre) do begin
     pos:= filepos(arc);
     read(arc, l);  // Guardamos la posición actual
     if (l.codigo = codigo) then begin
        encontre:= true;
     end;
  end;
  if (encontre) then begin
     seek(arc, 0);
     read(arc, cabecera);
     l.codigo:= cabecera.codigo;  // el registro borrado ahora guarda el enlace que tenía la cabecera
     seek(arc, pos);              // grabamos en su posición
     write(arc, l);
     cabecera.codigo:= pos * -1;  // actualizamos la cabecera para que apunte a este nuevo hueco
     seek(arc, 0);
     write(arc, cabecera);
     writeln('Libro eliminado correctamente');
  end 
  else
     writeln('No se encontro un libro con ese codigo');
  close(arc);
end;

procedure exportarArchivo(var arc: archivo);
var
  arc_texto: text;
  l: libro;
begin
  assign(arc_texto, 'libros.txt');
  reset(arc);
  rewrite(arc_texto);
  seek(arc, 1); // salteamos la cabecera
  while (not EOF(arc)) do begin
     read(arc, l);
     if (l.codigo > 0) then begin// excluimos los borrados
       writeln(arc_texto, l.codigo, ' ', l.precio:0:2, ' ', l.titulo, ' ' , l.autor, ' ', l.cantPaginas); 
       //writeln(txt, l.cantPaginas, ' ', l.autor);
     end;
  end;
  writeln('Contenido del archivo exportado correctamente');
  close(arc);
  close(arc_texto);
end;

procedure menu(var arc: archivo);
var
  opcion: integer;
begin
  writeln('Seleccione una opcion: ');
  writeln('1 - Crear archivo');
  writeln('2 - Dar de alta un libro');
  writeln('3 - Modificar un libro');
  writeln('4 - Eliminar un libro');
  writeln('5 - Exportar a un archivo de texto libros.txt excluyendo los borrados');
  writeln('6 - Salir y terminar la ejecucion del programa');
  readln(opcion);
  while (opcion <> 6) do begin
     case opcion of
         1: crearArchivo(arc);
         2: altaLibro(arc);
         3: modificarLibro(arc);
         4: eliminarLibro(arc);
         5: exportarArchivo(arc);
     else
         writeln('Opción inválida');
     end;
     writeln;
	 writeln('Seleccione una opción: ');
     writeln('1 - Crear archivo');
     writeln('2 - Dar de alta un libro');
     writeln('3 - Modificar un libro');
     writeln('4 - Eliminar un libro');
     writeln('5 - Exportar a un archivo de texto libros.txt excluyendo los borrados');
     writeln('6 - Salir y terminar la ejecucion del programa');
     readln(opcion);
  end;
end; 

var
  arc: archivo;
begin
  menu(arc);
end.
