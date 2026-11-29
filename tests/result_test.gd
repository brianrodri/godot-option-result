class_name ResultTest
extends GdUnitTestSuite


func test_ok_factory(
		x: Variant,
		_test_parameters := [
			[1],
			[null],
		],
):
	var output := Result.Ok(x)
	assert_bool(output.is_ok()).is_true()
	assert_that(output.unwrap()).is_equal(x)


func test_err_factory(
		e: Variant,
		_test_parameters := [
			[1],
			[null],
		],
):
	var output := Result.Err(e)
	assert_bool(output.is_err()).is_true()
	assert_that(output.unwrap_err()).is_equal(e)


func test_to_string_with_simple_types(
		input: Result,
		expected: String,
		_test_parameters := [
			# Oks
			[Result.Ok(null), "Ok(<null>)"],
			[Result.Ok(42), "Ok(42)"],
			[Result.Ok("42"), 'Ok("42")'],
			[Result.Ok(&"42"), 'Ok(&"42")'],
			[Result.Ok([1, 2, 3]), "Ok([1, 2, 3])"],
			[Result.Ok(["1", "2", "3"]), 'Ok(["1", "2", "3"])'],
			[Result.Ok({ a = 1 }), 'Ok({ &"a": 1 })'],
			[Result.Ok({ a = "1" }), 'Ok({ &"a": "1" })'],
			# GdErr(OK)
			[Result.GdErr(OK), "Ok(0)"],
			# Errs
			[Result.Err(null), "Err(<null>)"],
			[Result.Err(42), "Err(42)"],
			[Result.Err("42"), 'Err("42")'],
			[Result.Err([1, 2, 3]), "Err([1, 2, 3])"],
			[Result.Err(["1", "2", "3"]), 'Err(["1", "2", "3"])'],
			[Result.Err({ a = 1 }), 'Err({ &"a": 1 })'],
			[Result.Err({ a = "1" }), 'Err({ &"a": "1" })'],
		],
):
	assert_str(str(input)).is_equal(expected)


func test_to_string_with_builtin_gd_errors(
		e: Error,
		_test_parameters := [
			[FAILED],
			[ERR_UNAVAILABLE],
			[ERR_UNCONFIGURED],
			[ERR_UNAUTHORIZED],
			[ERR_PARAMETER_RANGE_ERROR],
			[ERR_OUT_OF_MEMORY],
			[ERR_FILE_NOT_FOUND],
			[ERR_FILE_BAD_DRIVE],
			[ERR_FILE_BAD_PATH],
			[ERR_FILE_NO_PERMISSION],
			[ERR_FILE_ALREADY_IN_USE],
			[ERR_FILE_CANT_OPEN],
			[ERR_FILE_CANT_WRITE],
			[ERR_FILE_CANT_READ],
			[ERR_FILE_UNRECOGNIZED],
			[ERR_FILE_CORRUPT],
			[ERR_FILE_MISSING_DEPENDENCIES],
			[ERR_FILE_EOF],
			[ERR_CANT_OPEN],
			[ERR_CANT_CREATE],
			[ERR_QUERY_FAILED],
			[ERR_ALREADY_IN_USE],
			[ERR_LOCKED],
			[ERR_TIMEOUT],
			[ERR_CANT_CONNECT],
			[ERR_CANT_RESOLVE],
			[ERR_CONNECTION_ERROR],
			[ERR_CANT_ACQUIRE_RESOURCE],
			[ERR_CANT_FORK],
			[ERR_INVALID_DATA],
			[ERR_INVALID_PARAMETER],
			[ERR_ALREADY_EXISTS],
			[ERR_DOES_NOT_EXIST],
			[ERR_DATABASE_CANT_READ],
			[ERR_DATABASE_CANT_WRITE],
			[ERR_COMPILATION_FAILED],
			[ERR_METHOD_NOT_FOUND],
			[ERR_LINK_FAILED],
			[ERR_SCRIPT_FAILED],
			[ERR_CYCLIC_LINK],
			[ERR_INVALID_DECLARATION],
			[ERR_DUPLICATE_SYMBOL],
			[ERR_PARSE_ERROR],
			[ERR_BUSY],
			[ERR_SKIP],
			[ERR_HELP],
			[ERR_BUG],
			[ERR_PRINTER_ON_FIRE],
		],
):
	var result := Result.GdErr(e)
	var expected_reason := error_string(e)
	assert_str(str(result)).is_equal('Err("{0}")'.format([expected_reason]))


func test_safe_call(
		f: Callable,
		args: Array,
		expectation: Result,
		_test_parameters := [
			[auto_free(Node.new()).is_node_ready, [], Result.Ok(false)],
			[Callable.create(auto_free(Node.new()), &"is_food_ready"), [], Result.Err(Result.ERR_UNSAFE_CALLABLE)],
			[auto_free(Node.new()).can_process, [1, 2, 3], Result.Err(Result.ERR_UNSAFE_ARGUMENTS)],
			[Callable.create(null, &"is_node_ready"), [], Result.Err(Result.ERR_UNSAFE_CALLABLE)],
			[Vector3.ONE.is_equal_approx, [Vector3.ONE], Result.Ok(true)],
			[auto_free(CustomClass.new(42)).mul_by, [2], Result.Ok(84)],
			[auto_free(CustomClass.new(42)).mul_by, [], Result.Err(Result.ERR_UNSAFE_ARGUMENTS)],
			[auto_free(CustomClass.new(42)).mul_by, [2, 3], Result.Err(Result.ERR_UNSAFE_ARGUMENTS)],
			[Callable.create(auto_free(CustomClass.new(42)), &"mul_by_two"), [2], Result.Err(Result.ERR_UNSAFE_CALLABLE)],
		],
):
	assert_that(Result.safe_call.bindv(args).call(f)).is_equal(expectation)


func test_safe_member(
		instance: Variant,
		member_name: StringName,
		expectation: Result,
		_test_parameters := [
			[auto_free(Node.new()), &"process_mode", Result.Ok(PROCESS_MODE_INHERIT)],
			[auto_free(Node.new()), &"process_lols", Result.Err(Result.ERR_UNSAFE_MEMBER_ACCESS)],
			[null, &"process_mode", Result.Err(Result.ERR_UNSAFE_MEMBER_ACCESS)],
			[Vector3.ONE, &"x", Result.Err(Result.ERR_UNSAFE_MEMBER_ACCESS)],
			[auto_free(CustomClass.new(42)), &"prop", Result.Ok(42)],
			[auto_free(CustomClass.new(42)), &"unknown_prop", Result.Err(Result.ERR_UNSAFE_MEMBER_ACCESS)],
		],
):
	assert_that(Result.safe_member(instance, member_name)).is_equal(expectation)


func test_safe_method_call(
		instance: Variant,
		method_name: StringName,
		arguments: Array,
		expectation: Result,
		_test_parameters := [
			[auto_free(Node.new()), &"is_node_ready", [], Result.Ok(false)],
			[auto_free(Node.new()), &"is_food_ready", [], Result.Err(Result.ERR_UNSAFE_METHOD_ACCESS)],
			[auto_free(Node.new()), &"can_process", [1, 2, 3], Result.Err(Result.ERR_UNSAFE_ARGUMENTS)],
			[null, &"is_node_ready", [], Result.Err(Result.ERR_UNSAFE_METHOD_ACCESS)],
			[Vector3.ONE, &"is_equal_approx", [Vector3.ONE], Result.Ok(true)],
			[auto_free(CustomClass.new(42)), &"mul_by", [2], Result.Ok(84)],
			[auto_free(CustomClass.new(42)), &"mul_by", [], Result.Err(Result.ERR_UNSAFE_ARGUMENTS)],
			[auto_free(CustomClass.new(42)), &"mul_by", [2, 3], Result.Err(Result.ERR_UNSAFE_ARGUMENTS)],
			[auto_free(CustomClass.new(42)), &"mul_by_two", [2], Result.Err(Result.ERR_UNSAFE_METHOD_ACCESS)],
		],
):
	assert_that(Result.safe_method_call.bindv(arguments).call(instance, method_name)).is_equal(expectation)


func test_is_ok(
		result: Result,
		expected: bool,
		_test_parameters := [
			[Result.Ok(-3), true],
			[Result.Err("Some error message"), false],
		],
):
	assert_bool(result.is_ok()).is_equal(expected)


func test_is_err(
		result: Result,
		expected: bool,
		_test_parameters := [
			[Result.Ok(-3), false],
			[Result.Err("Some error message"), true],
		],
):
	assert_bool(result.is_err()).is_equal(expected)


func test_is_ok_and(
		result: Result,
		predicate: Callable,
		expected: bool,
		_test_parameters := [
			[Result.Ok(1), is_positive, true],
			[Result.Ok(0), is_positive, false],
			[Result.Err(1), _never_gets_called, false],
		],
):
	assert_bool(result.is_ok_and(predicate)).is_equal(expected)


func test_is_err_and(
		result: Result,
		predicate: Callable,
		expected: bool,
		_test_parameters := [
			[Result.Err(1), is_positive, true],
			[Result.Err(0), is_positive, false],
			[Result.Ok(1), _never_gets_called, false],
		],
):
	assert_bool(result.is_err_and(predicate)).is_equal(expected)


func test_is_ok_and_member(
		result: Result,
		member_name: StringName,
		expected: bool,
		_test_parameters := [
			[Result.Ok(auto_free(CustomClass.new(42))), &"prop", true],
			[Result.Ok(auto_free(CustomClass.new(0))), &"prop", false],
			[Result.Ok(auto_free(CustomClass.new(42))), &"unknown_prop", false],
			[Result.Err(auto_free(CustomClass.new(42))), &"prop", false],
		],
):
	assert_bool(result.is_ok_and_member(member_name)).is_equal(expected)


func test_is_ok_and_method_call(
		result: Result,
		method_name: StringName,
		arguments: Array,
		expected: bool,
		_test_parameters := [
			[Result.Ok(auto_free(CustomClass.new(42))), &"mul_by", [2], true],
			[Result.Ok(auto_free(CustomClass.new(42))), &"mul_by", [0], false],
			[Result.Ok(auto_free(CustomClass.new(42))), &"mul_by", [], false],
			[Result.Ok(auto_free(CustomClass.new(42))), &"unknown_method", [], false],
			[Result.Err(auto_free(CustomClass.new(42))), &"mul_by", [2], false],
		],
):
	assert_bool(result.is_ok_and_method_call.bindv(arguments).call(method_name)).is_equal(expected)


func test_is_err_and_member(
		result: Result,
		member_name: StringName,
		expected: bool,
		_test_parameters := [
			[Result.Err(auto_free(CustomClass.new(42))), &"prop", true],
			[Result.Err(auto_free(CustomClass.new(0))), &"prop", false],
			[Result.Err(auto_free(CustomClass.new(42))), &"unknown_prop", false],
			[Result.Ok(auto_free(CustomClass.new(42))), &"prop", false],
		],
):
	assert_bool(result.is_err_and_member(member_name)).is_equal(expected)


func test_is_err_and_method_call(
		result: Result,
		method_name: StringName,
		arguments: Array,
		expected: bool,
		_test_parameters := [
			[Result.Err(auto_free(CustomClass.new(42))), &"mul_by", [2], true],
			[Result.Err(auto_free(CustomClass.new(42))), &"mul_by", [0], false],
			[Result.Err(auto_free(CustomClass.new(42))), &"mul_by", [], false],
			[Result.Err(auto_free(CustomClass.new(42))), &"unknown_method", [], false],
			[Result.Ok(auto_free(CustomClass.new(42))), &"mul_by", [2], false],
		],
):
	assert_bool(result.is_err_and_method_call.bindv(arguments).call(method_name)).is_equal(expected)


func test_pipe(
		input: Result,
		_test_parameters := [
			[Result.Ok(1)],
			[Result.Err(2)],
		],
):
	var callable = spy(identity)
	var returned = input.pipe(callable.call)
	assert_that(returned).is_equal(input)
	verify(callable, int(input.is_ok())).call(input.unwrap_or(any()))


func test_pipe_err(
		input: Result,
		_test_parameters := [
			[Result.Ok(1)],
			[Result.Err(2)],
		],
):
	var callable = spy(identity)
	var returned = input.pipe_err(callable.call)
	assert_that(returned).is_equal(input)
	verify(callable, int(input.is_err())).call(input.err().unwrap_or(any()))


func test_unwrap_returns_value_when_ok():
	assert_int(Result.Ok(2).unwrap()).is_equal(2)


func test_unwrap_fails_with_default_message_when_err() -> void:
	await (
			assert_error(func(): Result.Err(42).unwrap())
			.is_runtime_error("Assertion failed: " + Result.ERR_ILLEGAL_UNWRAP)
	)


func test_unwrap_err_returns_error_when_err():
	assert_str(Result.Err("emergency failure").unwrap_err()).is_equal("emergency failure")


func test_unwrap_err_fails_with_default_message_when_ok() -> void:
	await (
			assert_error(func(): Result.Ok(42).unwrap_err())
			.is_runtime_error("Assertion failed: " + Result.ERR_ILLEGAL_UNWRAP_ERR)
	)


func test_unwrap_or(
		input: Result,
		default: Variant,
		expected: Variant,
		_test_parameters := [
			[Result.Ok(9), 0, 9],
			[Result.Err("error"), 0, 0],
		],
):
	assert_that(input.unwrap_or(default)).is_equal(expected)


func test_unwrap_or_call(
		input: Result,
		callable: Callable,
		expected: Variant,
		_test_parameters := [
			[Result.Ok(1), _never_gets_called, 1],
			[Result.Err(1), double, 2],
		],
):
	assert_that(input.unwrap_or_call(callable)).is_equal(expected)


func test_map(
		input: Result,
		callable: Callable,
		expected: Result,
		_test_parameters := [
			[Result.Ok(1), double, Result.Ok(2)],
			[Result.Err(1), _never_gets_called, Result.Err(1)],
		],
):
	assert_that(input.map(callable)).is_equal(expected)


func test_map_err(
		input: Result,
		callable: Callable,
		expected: Result,
		_test_parameters := [
			[Result.Ok(1), _never_gets_called, Result.Ok(1)],
			[Result.Err(1), double, Result.Err(2)],
		],
):
	assert_that(input.map_err(callable)).is_equal(expected)


func test_map_err_member(
		input: Result,
		member_name: StringName,
		expected: Result,
		_test_parameters := [
			[Result.Ok(42), &"prop", Result.Ok(42)],
			[Result.Err(auto_free(CustomClass.new(7))), &"prop", Result.Err(7)],
			[Result.Err(auto_free(CustomClass.new(7))), &"unknown_prop", Result.Err(Result.ERR_UNSAFE_MEMBER_ACCESS)],
		],
):
	assert_that(input.map_err_member(member_name)).is_equal(expected)


func test_map_err_method_call(
		input: Result,
		method_name: StringName,
		arguments: Array,
		expected: Result,
		_test_parameters := [
			[Result.Ok(42), &"mul_by", [2], Result.Ok(42)],
			[Result.Err(auto_free(CustomClass.new(7))), &"mul_by", [2], Result.Err(14)],
			[Result.Err(auto_free(CustomClass.new(7))), &"mul_by", [], Result.Err(Result.ERR_UNSAFE_ARGUMENTS)],
			[Result.Err(auto_free(CustomClass.new(7))), &"unknown_method", [], Result.Err(Result.ERR_UNSAFE_METHOD_ACCESS)],
		],
):
	assert_that(input.map_err_method_call.bindv(arguments).call(method_name)).is_equal(expected)


func test_map_or(
		input: Result,
		default: Variant,
		callable: Callable,
		expected: Variant,
		_test_parameters := [
			[Result.Ok(1), 0, double, 2],
			[Result.Err(1), 0, _never_gets_called, 0],
		],
):
	assert_that(input.map_or(default, callable)).is_equal(expected)


func test_map_or_call(
		input: Result,
		default_provider: Callable,
		callable: Callable,
		expected: Variant,
		_test_parameters := [
			[Result.Ok(1), _never_gets_called, double, 2],
			[Result.Err(3), identity, _never_gets_called, 3],
		],
):
	assert_that(input.map_or_call(default_provider, callable)).is_equal(expected)


func test_map_err_or(
		input: Result,
		default: Variant,
		callable: Callable,
		expected: Variant,
		_test_parameters := [
			[Result.Ok(1), 0, _never_gets_called, 0],
			[Result.Err(1), 0, double, 2],
		],
):
	assert_that(input.map_err_or(default, callable)).is_equal(expected)


func test_map_err_or_call(
		input: Result,
		default_provider: Callable,
		callable: Callable,
		expected: Variant,
		_test_parameters := [
			[Result.Ok(3), identity, _never_gets_called, 3],
			[Result.Err(1), _never_gets_called, double, 2],
		],
):
	assert_that(input.map_err_or_call(default_provider, callable)).is_equal(expected)


func test_and_then(
		self_result: Result,
		other: Result,
		expected: Result,
		_test_parameters := [
			[Result.Ok(2), Result.Err("late error"), Result.Err("late error")],
			[Result.Err("early error"), Result.Ok("foo"), Result.Err("early error")],
			[Result.Err("not a 2"), Result.Err("late error"), Result.Err("not a 2")],
			[Result.Ok(2), Result.Ok("different result type"), Result.Ok("different result type")],
		],
):
	assert_that(self_result.and_then(other)).is_equal(expected)


func test_and_then_call(
		input: Result,
		callable: Callable,
		expected: Result,
		_test_parameters := [
			[Result.Ok(1), Result.Ok, Result.Ok(1)],
			[Result.Ok(1), Result.Err, Result.Err(1)],
			[Result.Err(2), _never_gets_called, Result.Err(2)],
		],
):
	assert_that(input.and_then_call(callable)).is_equal(expected)


func test_or_else(
		self_result: Result,
		other: Result,
		expected: Result,
		_test_parameters := [
			[Result.Ok(2), Result.Err("late error"), Result.Ok(2)],
			[Result.Err("early error"), Result.Ok(2), Result.Ok(2)],
			[Result.Err("not a 2"), Result.Err("late error"), Result.Err("late error")],
			[Result.Ok(2), Result.Ok(100), Result.Ok(2)],
		],
):
	assert_that(self_result.or_else(other)).is_equal(expected)


func test_or_else_call(
		input: Result,
		callable: Callable,
		expected: Result,
		_test_parameters := [
			[Result.Ok(1), _never_gets_called, Result.Ok(1)],
			[Result.Err(2), Result.Ok, Result.Ok(2)],
			[Result.Err(2), Result.Err, Result.Err(2)],
		],
):
	assert_that(input.or_else_call(callable)).is_equal(expected)


func test_ok(
		input: Result,
		expected: Option,
		_test_parameters := [
			[Result.Ok(2), Option.Some(2)],
			[Result.Err("Nothing here"), Option.None],
		],
):
	assert_that(input.ok()).is_equal(expected)


func test_err(
		input: Result,
		expected: Option,
		_test_parameters := [
			[Result.Ok(2), Option.None],
			[Result.Err("Nothing here"), Option.Some("Nothing here")],
		],
):
	assert_that(input.err()).is_equal(expected)


func test_flatten(
		input: Result,
		expected: Result,
		_test_parameters := [
			[Result.Ok(Result.Ok(Result.Ok(5))), Result.Ok(Result.Ok(5))],
			[Result.Ok(Result.Ok("hello")), Result.Ok("hello")],
			[Result.Ok(Result.Err(6)), Result.Err(6)],
			[Result.Err(6), Result.Err(6)],
			[Result.Err(Result.Ok("uh-oh")), Result.Err(Result.Ok("uh-oh"))],
		],
):
	assert_that(input.flatten()).is_equal(expected)


func test_invert(
		input: Result,
		expected: Result,
		_test_parameters := [
			[Result.Ok(1), Result.Err(1)],
			[Result.Err(1), Result.Ok(1)],
		],
):
	assert_that(input.invert()).is_equal(expected)


func test_transpose(
		input: Result,
		expected: Option,
		_test_parameters := [
			[Result.Ok(Option.None), Option.None],
			[Result.Ok(Option.Some(5)), Option.Some(Result.Ok(5))],
			[Result.Err("SomeErr"), Option.Some(Result.Err("SomeErr"))],
		],
):
	assert_that(input).is_equal(expected.transpose())
	assert_that(input.transpose()).is_equal(expected)
	assert_that(input.transpose().transpose()).is_equal(input)


func test_transpose_with_non_option_value():
	var ok_value_but_not_option := Result.Ok(42)
	var some_invalid_data_error := Option.Some(Result.Err(Result.ERR_ILLEGAL_TRANSPOSE))
	assert_that(ok_value_but_not_option.transpose()).is_equal(some_invalid_data_error)


func test_map_member(
		input: Result,
		member_name: StringName,
		expected: Result,
		_test_parameters := [
			[Result.Err("e"), &"prop", Result.Err("e")],
			[Result.Ok(auto_free(CustomClass.new(42))), &"prop", Result.Ok(42)],
			[Result.Ok(auto_free(CustomClass.new(42))), &"unknown_prop", Result.Err(Result.ERR_UNSAFE_MEMBER_ACCESS)],
		],
):
	assert_that(input.map_member(member_name)).is_equal(expected)


func test_map_method_call(
		input: Result,
		method_name: StringName,
		arguments: Array,
		expected: Result,
		_test_parameters := [
			[Result.Err("e"), &"mul_by", [2], Result.Err("e")],
			[Result.Ok(auto_free(CustomClass.new(42))), &"mul_by", [2], Result.Ok(84)],
			[Result.Ok(auto_free(CustomClass.new(42))), &"mul_by", [], Result.Err(Result.ERR_UNSAFE_ARGUMENTS)],
			[Result.Ok(auto_free(CustomClass.new(42))), &"unknown_method", [], Result.Err(Result.ERR_UNSAFE_METHOD_ACCESS)],
		],
):
	assert_that(input.map_method_call.bindv(arguments).call(method_name)).is_equal(expected)


func test_map_member_or(
		input: Result,
		default: Variant,
		member_name: StringName,
		expected: Variant,
		_test_parameters := [
			[Result.Err("e"), "default", &"prop", "default"],
			[Result.Ok(auto_free(CustomClass.new(42))), -1, &"prop", 42],
			[Result.Ok(auto_free(CustomClass.new(42))), -1, &"unknown_prop", -1],
		],
):
	assert_that(input.map_member_or(default, member_name)).is_equal(expected)


func test_map_method_call_or(
		input: Result,
		default: Variant,
		method_name: StringName,
		arguments: Array,
		expected: Variant,
		_test_parameters := [
			[Result.Err("e"), -1, &"mul_by", [2], -1],
			[Result.Ok(auto_free(CustomClass.new(42))), -1, &"mul_by", [2], 84],
			[Result.Ok(auto_free(CustomClass.new(42))), -1, &"mul_by", [], -1],
			[Result.Ok(auto_free(CustomClass.new(42))), -1, &"unknown_method", [], -1],
		],
):
	assert_that(input.map_method_call_or.bindv(arguments).call(default, method_name)).is_equal(expected)


func test_map_member_or_call(
		input: Result,
		default_provider: Callable,
		member_name: StringName,
		expected: Variant,
		_test_parameters := [
			[Result.Err(1), identity, &"prop", 1],
			[Result.Ok(auto_free(CustomClass.new(2))), _never_gets_called, &"prop", 2],
			[Result.Ok(3), identity, &"prop", 3],
		],
):
	assert_that(input.map_member_or_call(default_provider, member_name)).is_equal(expected)


func test_map_method_call_or_call(
		input: Result,
		default_provider: Callable,
		method_name: StringName,
		arguments: Array,
		expected: Variant,
		_test_parameters := [
			[Result.Err(1), identity, &"mul_by", [3], 1],
			[Result.Ok(auto_free(CustomClass.new(2))), _never_gets_called, &"mul_by", [3], 6],
			[Result.Ok(3), identity, &"mul_by", [3], 3],
		],
):
	assert_that(input.map_method_call_or_call.bindv(arguments).call(default_provider, method_name)).is_equal(expected)


func test_map_err_member_or(
		input: Result,
		default: Variant,
		member_name: StringName,
		expected: Variant,
		_test_parameters := [
			[Result.Ok(1), 0, &"prop", 0],
			[Result.Err(auto_free(CustomClass.new(2))), 0, &"prop", 2],
			[Result.Err(auto_free(CustomClass.new(2))), 0, &"unknown_prop", 0],
		],
):
	assert_that(input.map_err_member_or(default, member_name)).is_equal(expected)


func test_map_err_method_call_or(
		input: Result,
		default: Variant,
		method_name: StringName,
		arguments: Array,
		expected: Variant,
		_test_parameters := [
			[Result.Ok(1), 0, &"mul_by", [3], 0],
			[Result.Err(auto_free(CustomClass.new(2))), 0, &"mul_by", [3], 6],
			[Result.Err(auto_free(CustomClass.new(2))), 0, &"mul_by", [], 0],
			[Result.Err(auto_free(CustomClass.new(2))), 0, &"unknown_method", [], 0],
		],
):
	assert_that(input.map_err_method_call_or.bindv(arguments).call(default, method_name)).is_equal(expected)


func test_map_err_member_or_call(
		input: Result,
		default_provider: Callable,
		member_name: StringName,
		expected: Variant,
		_test_parameters := [
			[Result.Ok(1), identity, &"prop", 1],
			[Result.Err(auto_free(CustomClass.new(2))), _never_gets_called, &"prop", 2],
			[Result.Err(3), identity, &"prop", 3],
		],
):
	assert_that(input.map_err_member_or_call(default_provider, member_name)).is_equal(expected)


func test_map_err_method_call_or_call(
		input: Result,
		default_provider: Callable,
		method_name: StringName,
		arguments: Array,
		expected: Variant,
		_test_parameters := [
			[Result.Ok(1), identity, &"mul_by", [3], 1],
			[Result.Err(auto_free(CustomClass.new(2))), _never_gets_called, &"mul_by", [3], 6],
			[Result.Err(3), identity, &"mul_by", [3], 3],
		],
):
	assert_that(input.map_err_method_call_or_call.bindv(arguments).call(default_provider, method_name)).is_equal(expected)


func test_and_then_member(
		input: Result,
		member_name: StringName,
		expected: Result,
		_test_parameters := [
			[Result.Err("e"), &"inner_result", Result.Err("e")],
			[Result.Ok(auto_free(CustomClass.new(0, Result.Ok(42)))), &"inner_result", Result.Ok(42)],
			[Result.Ok(auto_free(CustomClass.new(0, Result.Err("inner")))), &"inner_result", Result.Err("inner")],
			[Result.Ok(auto_free(CustomClass.new(0))), &"unknown_prop", Result.Err(Result.ERR_UNSAFE_MEMBER_ACCESS)],
		],
):
	assert_that(input.and_then_member(member_name)).is_equal(expected)


func test_and_then_method_call(
		input: Result,
		method_name: StringName,
		arguments: Array,
		expected: Result,
		_test_parameters := [
			[Result.Err("e"), &"get_result", [Result.Ok(42)], Result.Err("e")],
			[Result.Ok(auto_free(CustomClass.new(0))), &"get_result", [Result.Ok(42)], Result.Ok(42)],
			[Result.Ok(auto_free(CustomClass.new(0))), &"get_result", [Result.Err("inner")], Result.Err("inner")],
			[Result.Ok(auto_free(CustomClass.new(0))), &"unknown_method", [], Result.Err(Result.ERR_UNSAFE_METHOD_ACCESS)],
		],
):
	assert_that(input.and_then_method_call.bindv(arguments).call(method_name)).is_equal(expected)


func test_or_else_member(
		input: Result,
		member_name: StringName,
		expected: Result,
		_test_parameters := [
			[Result.Ok(42), &"prop", Result.Ok(42)],
			[Result.Err(auto_free(CustomClass.new(7))), &"prop", Result.Ok(7)],
			[Result.Err(auto_free(CustomClass.new(7))), &"unknown_prop", Result.Err(Result.ERR_UNSAFE_MEMBER_ACCESS)],
		],
):
	assert_that(input.or_else_member(member_name)).is_equal(expected)


func test_or_else_method_call(
		input: Result,
		method_name: StringName,
		arguments: Array,
		expected: Result,
		_test_parameters := [
			[Result.Ok(42), &"mul_by", [2], Result.Ok(42)],
			[Result.Err(auto_free(CustomClass.new(7))), &"mul_by", [2], Result.Ok(14)],
			[Result.Err(auto_free(CustomClass.new(7))), &"mul_by", [], Result.Err(Result.ERR_UNSAFE_ARGUMENTS)],
			[Result.Err(auto_free(CustomClass.new(7))), &"unknown_method", [], Result.Err(Result.ERR_UNSAFE_METHOD_ACCESS)],
		],
):
	assert_that(input.or_else_method_call.bindv(arguments).call(method_name)).is_equal(expected)


func test_flatten_with_non_result_value():
	var input := Result.Ok(42)
	assert_that(input.flatten()).is_equal(input)


func double(x: int) -> int:
	return x * 2


func is_positive(x: int) -> bool:
	return x > 0


func identity(x: Variant) -> Variant:
	return x


func _never_gets_called(..._arguments: Array) -> Variant:
	fail("callback must not be called")
	return null


class CustomClass:
	var prop: int
	var inner_result: Result


	func _init(value: int, res: Result = null) -> void:
		prop = value
		inner_result = res if res != null else Result.Err(0)


	func mul_by(x: int) -> int:
		return prop * x


	func get_result(res: Result) -> Result:
		return res
