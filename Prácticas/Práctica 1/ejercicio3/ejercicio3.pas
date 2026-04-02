program ej3;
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

procedure menu(var arc: empleados);
var
  opcion: integer;
begin
  writeln('Seleccione una opción: ');
  writeln('1 - Buscar empleado por nombre o apellido');
  writeln('2 - Listar todos los empleados');
  writeln('3 - Listar empleados mayores a 70 años, proximos a jubilarse');
  writeln('4 - Salir y terminar la ejecucion del programa');
  readln(opcion);
  while (opcion <> 4) do begin
     case opcion of
         1: buscarEmpleado(arc);
         2: listarEmpleados(arc);
         3: listarMayores70(arc);
     else
         writeln('Opción inválida');
     end;
     writeln;
	 writeln('Seleccione una opción: ');
     writeln('1 - Buscar empleado por nombre o apellido');
     writeln('2 - Listar todos los empleados');
     writeln('3 - Listar empleados mayores a 70 años, proximos a jubilarse');
     writeln('4 - Salir y terminar la ejecucion del programa');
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
