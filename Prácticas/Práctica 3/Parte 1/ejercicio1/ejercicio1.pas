program ej1;
type
  empleado = record
     numero: integer;
     apellido: string;
     nombre: string;  
     edad: integer;
     dni: integer;
  end;
  
  empleados = file of empleado;

procedure leerEmpleado(var e: empleado);
begin
  write('Ingrese el apellido del empleado: ');
  readln(e.apellido);
  if (e.apellido <> 'fin') then begin
     write('Nombre del empleado: ');
     readln(e.nombre);
     write('Numero de empleado: ');
     readln(e.numero);
     write('Edad: ');
     readln(e.edad);
     write('DNI: ');
     readln(e.dni);
     writeln();
  end;
end;

procedure agregarEmpleados(var arc: empleados);
var
  e: empleado;
begin
  leerEmpleado(e);
  while (e.apellido <> 'fin') do begin
     write(arc, e);
     leerEmpleado(e);
  end;
  close(arc);
end;

procedure imprimirEmpleado(e: empleado);
begin
  writeln('Empleado número: ', e.numero);
  writeln('Nombre: ', e.nombre, ' ', e.apellido);
  writeln('Edad: ', e.edad, ' - DNI: ', e.dni);
  writeln('--------------------------------------');
end;

procedure buscarEmpleado(var arc: empleados);
var
  buscar: string;
  e: empleado;
begin
  reset(arc);
  writeln('Ingrese el nombre o el apellido del empleado a buscar: ');
  readln(buscar);
  writeln('Empleados con nombre o apellido iguales a ', buscar, ': ');
  while (not EOF(arc)) do begin
     read(arc, e);
     if ((e.nombre = buscar) or (e.apellido = buscar)) then
       imprimirEmpleado(e);
  end;
  close(arc);
end;

procedure listarEmpleados(var arc: empleados);
var
  e: empleado;
begin
  reset(arc);
  while (not EOF(arc)) do begin
     read(arc, e);
	 imprimirEmpleado(e);
  end;
  close(arc);
end;

procedure listarMayores70(var arc: empleados);
var
  e: empleado;
begin
  reset(arc);
  while (not EOF(arc)) do begin
     read(arc, e);
     if (e.edad > 70) then
	   imprimirEmpleado(e);
  end;
  close(arc);
end;

// inciso a)
function existeEmpleado(var arc: empleados; numero: integer): boolean;
var
  e: empleado;
  encontre: boolean;
begin
  encontre:= false;
  while (not EOF(arc)) and (not encontre) do begin
     read(arc, e);
     if (e.numero = numero) then
       encontre:= true;
  end;
  existeEmpleado:= encontre;
end;

procedure agregarNuevoEmpleado(var arc: empleados);
var
  e: empleado;
begin
  reset(arc);
  leerEmpleado(e);
  while (e.apellido <> 'fin') do begin
     if (not existeEmpleado(arc, e.numero)) then begin
         seek(arc, filesize(arc));
         write(arc, e);
     end;
     leerEmpleado(e);
  end;
  close(arc);
end;

// inciso b)
procedure modificarEdad(var arc: empleados);
var
  e: empleado;
  encontre: boolean;
  num, edad: integer;
begin
  reset(arc);
  writeln('Ingrese un numero de empleado: ');
  readln(num);
  encontre:= false;
  while (not EOF(arc)) and (not encontre) do begin
     read(arc, e);
     if (e.numero = num) then begin
       encontre:= true;
       write('Ingrese la nueva edad del empleado: ');
       readln(edad);
       e.edad:= edad;
       seek(arc, filePos(arc) - 1);
       write(arc, e);
     end;
  end;
  if (encontre) then
     writeln('La edad del empleado se modifico correctamente')
  else
     writeln('No se encontro un empleado con ese numero');
  close(arc);
end;

// inciso c)
procedure exportarTexto(var arc: empleados);
var
  arc_texto: text;
  e: empleado;
begin
  assign(arc_texto, 'todos_empleados.txt');
  reset(arc);
  rewrite(arc_texto);
  while (not EOF(arc)) do begin
     read(arc, e);
     with e do writeln(arc_texto, ' ', numero, ' ', apellido, ' ', nombre, ' ', edad, ' ', dni);
  end;
  writeln('Contenido del archivo exportado correctamente');
  close(arc);
  close(arc_texto);
end;

// inciso d)
procedure exportarTextoSinDNI(var arc: empleados);
var
  arc_texto: text;
  e: empleado;
begin
  assign(arc_texto, 'faltaDNIEmpleado.txt');
  reset(arc);
  rewrite(arc_texto);
  while (not EOF(arc)) do begin
     read(arc, e);
     if (e.dni = 0) then
        with e do writeln(arc_texto, ' ', numero, ' ', apellido, ' ', nombre, ' ', edad, ' ', dni);
  end;
  writeln('Contenido del archivo exportado correctamente');
  close(arc);
  close(arc_texto);
end;

// eliminar empleado
procedure eliminarEmpleado(var arc: empleados);
var
  numero, pos: integer;
  e, ultimo: empleado;
  encontre: boolean;
begin
  reset(arc);
  write('Ingrese el número de empleado a eliminar: ');
  readln(numero);
  encontre:= false;
  while (not EOF(arc)) and (not encontre) do begin
     read(arc, e);
     if (e.numero = numero) then begin
        encontre:= true;
        pos:= filepos(arc) - 1;  // posición del registro a borrar
     end;
  end;
  if (encontre) then begin
     // Ir al último registro
     seek(arc, filesize(arc) - 1);
     read(arc, ultimo);
     // Volver a la posición del eliminado
     seek(arc, pos);
     write(arc, ultimo);
     // Truncar el archivo (eliminar último)
     seek(arc, filesize(arc) - 1);
     truncate(arc);
     writeln('Empleado eliminado correctamente');
  end
  else begin
      writeln('No se encontró el empleado.');
      
  end;
  close(arc);
end;

procedure menu(var arc: empleados);
var
  opcion: integer;
begin
  writeln('Seleccione una opción: ');
  writeln('1 - Buscar empleado por nombre o apellido');
  writeln('2 - Listar todos los empleados');
  writeln('3 - Listar empleados mayores a 70 años, proximos a jubilarse');
  writeln('4 - Agregar un nuevo empleado');
  writeln('5 - Modificar la edad de un empleado');
  writeln('6 - Exportar contenido a un archivo de texto llamado "todos_empleados.txt"');
  writeln('7 - Exportar contenido a un archivo los empleados que no tengan cargados el DNI');
  writeln('8 - Eliminar un empleado');
  writeln('9 - Salir y terminar la ejecucion del programa');
  readln(opcion);
  while (opcion <> 9) do begin
     case opcion of
         1: buscarEmpleado(arc);
         2: listarEmpleados(arc);
         3: listarMayores70(arc);
         4: agregarNuevoEmpleado(arc);
         5: modificarEdad(arc);
         6: exportarTexto(arc);
         7: exportarTextoSinDNI(arc);
         8: eliminarEmpleado(arc);
     else
         writeln('Opción inválida');
     end;
     writeln;
	 writeln('Seleccione una opción: ');
     writeln('1 - Buscar empleado por nombre o apellido');
     writeln('2 - Listar todos los empleados');
     writeln('3 - Listar empleados mayores a 70 años, proximos a jubilarse');
     writeln('4 - Agregar un nuevo empleado');
     writeln('5 - Modificar la edad de un empleado');
     writeln('6 - Exportar contenido a un archivo de texto llamado "todos_empleados.txt"');
     writeln('7 - Exportar contenido a un archivo los empleados que no tengan cargados el DNI');
     writeln('8 - Eliminar un empleado');
     writeln('9 - Salir y terminar la ejecucion del programa');
     readln(opcion);
  end;
end;

var
  nombre: string;
  arc_empleados: empleados;
begin
  write('Ingrese el nombre del archivo: ');
  readln(nombre);
  assign(arc_empleados, nombre);
  rewrite(arc_empleados);
  agregarEmpleados(arc_empleados);
  menu(arc_empleados);
end.
