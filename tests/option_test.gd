class_name OptionTest
extends GdUnitTestSuite


func test_some_factory(
		x: Variant,
		_test_parameters := [
			[1],
			[null],
		],
):
	var output := Option.Some(x)
	assert_bool(output.is_some()).is_true()
	assert_that(output.unwrap()).is_equal(x)


func test_from_member(
		instance: Variant,
		member_name: StringName,
		expectation: Option,
		_test_parameters := [
			[auto_free(Node.new()), &"process_mode", Option.Some(PROCESS_MODE_INHERIT)],
			[auto_free(Node.new()), &"process_lols", Option.None],
			[null, &"process_mode", Option.None],
			[Vector3.ONE, &"x", Option.None],
			[auto_free(CustomClass.new(42)), &"prop", Option.Some(42)],
			[auto_free(CustomClass.new(42)), &"unknown_prop", Option.None],
		],
):
	assert_that(Option.from_member(instance, member_name)).is_equal(expectation)


func test_from_method_call(
		instance: Variant,
		method_name: StringName,
		arguments: Array,
		expectation: Option,
		_test_parameters := [
			[auto_free(Node.new()), &"is_node_ready", [], Option.Some(false)],
			[auto_free(Node.new()), &"is_food_ready", [], Option.None],
			[auto_free(Node.new()), &"can_process", [1, 2, 3], Option.None],
			[null, &"is_node_ready", [], Option.None],
			[Vector3.ONE, &"is_equal_approx", [Vector3.ONE], Option.Some(true)],
			[auto_free(CustomClass.new(42)), &"mul_by", [2], Option.Some(84)],
			[auto_free(CustomClass.new(42)), &"mul_by", [], Option.None],
			[auto_free(CustomClass.new(42)), &"mul_by", [2, 3], Option.None],
			[auto_free(CustomClass.new(42)), &"mul_by_two", [2], Option.None],
		],
):
	assert_that(Option.from_method_call.bindv(arguments).call(instance, method_name)).is_equal(expectation)


func test_to_string_with_simple_types(
		input: Option,
		expected: String,
		_test_parameters := [
			[Option.None, "None"],
			[Option.Some(null), "Some(<null>)"],
			[Option.Some(42), "Some(42)"],
			[Option.Some("42"), 'Some("42")'],
			[Option.Some(&"42"), 'Some(&"42")'],
			[Option.Some([1, 2, 3]), "Some([1, 2, 3])"],
			[Option.Some(["1", "2", "3"]), 'Some(["1", "2", "3"])'],
			[Option.Some({ a = 1 }), 'Some({ &"a": 1 })'],
			[Option.Some({ a = "1" }), 'Some({ &"a": "1" })'],
		],
):
	assert_str(str(input)).is_equal(expected)


func test_is_some(
		input: Option,
		expected: bool,
		_test_parameters := [
			[Option.Some(2), true],
			[Option.None, false],
		],
):
	assert_bool(input.is_some()).is_equal(expected)


func test_is_none(
		input: Option,
		expected: bool,
		_test_parameters := [
			[Option.Some(2), false],
			[Option.None, true],
		],
):
	assert_bool(input.is_none()).is_equal(expected)


func test_is_some_and(
		input: Option,
		predicate: Callable,
		expected: bool,
		_test_parameters := [
			[Option.Some(1), is_positive, true],
			[Option.Some(0), is_positive, false],
			[Option.None, _never_gets_called, false],
		],
):
	assert_bool(input.is_some_and(predicate)).is_equal(expected)


func test_is_none_or(
		input: Option,
		predicate: Callable,
		expected: bool,
		_test_parameters := [
			[Option.Some(1), is_positive, true],
			[Option.Some(0), is_positive, false],
			[Option.None, _never_gets_called, true],
		],
):
	assert_bool(input.is_none_or(predicate)).is_equal(expected)


func test_is_some_and_member(
		input: Option,
		member_name: StringName,
		expected: bool,
		_test_parameters := [
			[Option.Some(auto_free(CustomClass.new(42))), &"prop", true],
			[Option.Some(auto_free(CustomClass.new(0))), &"prop", false],
			[Option.Some(auto_free(CustomClass.new(42))), &"unknown_prop", false],
			[Option.None, &"prop", false],
		],
):
	assert_bool(input.is_some_and_member(member_name)).is_equal(expected)


func test_is_some_and_method_call(
		input: Option,
		method_name: StringName,
		arguments: Array,
		expected: bool,
		_test_parameters := [
			[Option.Some(auto_free(CustomClass.new(42))), &"mul_by", [2], true],
			[Option.Some(auto_free(CustomClass.new(42))), &"mul_by", [0], false],
			[Option.Some(auto_free(CustomClass.new(42))), &"mul_by", [], false],
			[Option.Some(auto_free(CustomClass.new(42))), &"unknown_method", [], false],
			[Option.None, &"mul_by", [2], false],
		],
):
	assert_bool(input.is_some_and_method_call.bindv(arguments).call(method_name)).is_equal(expected)


func test_is_none_or_member(
		input: Option,
		member_name: StringName,
		expected: bool,
		_test_parameters := [
			[Option.Some(auto_free(CustomClass.new(42))), &"prop", true],
			[Option.Some(auto_free(CustomClass.new(0))), &"prop", false],
			[Option.Some(auto_free(CustomClass.new(42))), &"unknown_prop", false],
			[Option.None, &"prop", true],
		],
):
	assert_bool(input.is_none_or_member(member_name)).is_equal(expected)


func test_is_none_or_method_call(
		input: Option,
		method_name: StringName,
		arguments: Array,
		expected: bool,
		_test_parameters := [
			[Option.Some(auto_free(CustomClass.new(42))), &"mul_by", [2], true],
			[Option.Some(auto_free(CustomClass.new(42))), &"mul_by", [0], false],
			[Option.Some(auto_free(CustomClass.new(42))), &"mul_by", [], false],
			[Option.Some(auto_free(CustomClass.new(42))), &"unknown_method", [], false],
			[Option.None, &"mul_by", [2], true],
		],
):
	assert_bool(input.is_none_or_method_call.bindv(arguments).call(method_name)).is_equal(expected)


func test_iterate_none():
	var found := []
	for value in Option.None:
		found.append(value)
	assert_array(found).is_empty()


func test_iterate_some():
	var found := []
	for value in Option.Some(42):
		found.append(value)
	assert_array(found).contains_exactly(42)


func test_pipe(
		input: Option,
		_test_parameters := [
			[Option.Some(1)],
			[Option.None],
		],
):
	var callable = spy(identity)
	var returned = input.pipe(callable.call)
	verify(callable, int(input.is_some())).call(input.unwrap_or(any()))
	assert_that(returned).is_equal(input)


func test_unwrap_returns_value_when_some():
	assert_that(Option.Some("air").unwrap()).is_equal("air")


func test_unwrap_fails_with_default_message_when_none() -> void:
	await assert_error(Option.None.unwrap).is_runtime_error("Assertion failed: %s" % Option.ERR_ILLEGAL_UNWRAP)


func test_unwrap_or(
		input: Option,
		default: Variant,
		expected: Variant,
		_test_parameters := [
			[Option.Some("car"), "bike", "car"],
			[Option.None, "bike", "bike"],
		],
):
	assert_that(input.unwrap_or(default)).is_equal(expected)


func test_unwrap_or_call(
		input: Option,
		callable: Callable,
		expected: Variant,
		_test_parameters := [
			[Option.Some(1), _never_gets_called, 1],
			[Option.None, identity.bind(2), 2],
		],
):
	assert_that(input.unwrap_or_call(callable)).is_equal(expected)


func test_map(
		input: Option,
		callable: Callable,
		expected: Option,
		_test_parameters := [
			[Option.Some(1), double, Option.Some(2)],
			[Option.None, _never_gets_called, Option.None],
		],
):
	assert_that(input.map(callable)).is_equal(expected)


func test_map_or(
		input: Option,
		default: Variant,
		callable: Callable,
		expected: Variant,
		_test_parameters := [
			[Option.Some(1), 0, double, 2],
			[Option.None, 0, _never_gets_called, 0],
		],
):
	assert_that(input.map_or(default, callable)).is_equal(expected)


func test_map_or_call(
		input: Option,
		default_provider: Callable,
		callable: Callable,
		expected: Variant,
		_test_parameters := [
			[Option.Some(1), _never_gets_called, double, 2],
			[Option.None, identity.bind(0), _never_gets_called, 0],
		],
):
	assert_that(input.map_or_call(default_provider, callable)).is_equal(expected)


func test_keep_when(
		input: Option,
		predicate: Callable,
		expected: Option,
		_test_parameters := [
			[Option.None, _never_gets_called, Option.None],
			[Option.Some(0), is_positive, Option.None],
			[Option.Some(1), is_positive, Option.Some(1)],
		],
):
	assert_that(input.keep_when(predicate)).is_equal(expected)


func test_drop_when(
		input: Option,
		predicate: Callable,
		expected: Option,
		_test_parameters := [
			[Option.None, _never_gets_called, Option.None],
			[Option.Some(1), is_positive, Option.None],
			[Option.Some(0), is_positive, Option.Some(0)],
		],
):
	assert_that(input.drop_when(predicate)).is_equal(expected)


func test_and_then(
		self_opt: Option,
		other: Option,
		expected: Option,
		_test_parameters := [
			[Option.Some(2), Option.None, Option.None],
			[Option.None, Option.Some("foo"), Option.None],
			[Option.Some(2), Option.Some("foo"), Option.Some("foo")],
			[Option.None, Option.None, Option.None],
		],
):
	assert_that(self_opt.and_then(other)).is_equal(expected)


func test_and_then_call(
		input: Option,
		callable: Callable,
		expected: Option,
		_test_parameters := [
			[Option.Some(1), Option.Some, Option.Some(1)],
			[Option.Some(1), always_none, Option.None],
			[Option.None, _never_gets_called, Option.None],
		],
):
	assert_that(input.and_then_call(callable)).is_equal(expected)


func test_or_else(
		self_opt: Option,
		other: Option,
		expected: Option,
		_test_parameters := [
			[Option.Some(2), Option.None, Option.Some(2)],
			[Option.None, Option.Some(100), Option.Some(100)],
			[Option.Some(2), Option.Some(100), Option.Some(2)],
			[Option.None, Option.None, Option.None],
		],
):
	assert_that(self_opt.or_else(other)).is_equal(expected)


func test_or_else_call(
		input: Option,
		callable: Callable,
		expected: Option,
		_test_parameters := [
			[Option.Some(1), _never_gets_called, Option.Some(1)],
			[Option.None, Option.Some.bind(2), Option.Some(2)],
			[Option.None, always_none, Option.None],
		],
):
	assert_that(input.or_else_call(callable)).is_equal(expected)


func test_xor_with(
		a: Option,
		b: Option,
		expected: Option,
		_test_parameters := [
			[Option.Some(1), Option.None, Option.Some(1)],
			[Option.None, Option.Some(2), Option.Some(2)],
			[Option.Some(1), Option.Some(2), Option.None],
			[Option.None, Option.None, Option.None],
		],
):
	assert_that(a.xor_with(b)).is_equal(expected)


func test_flatten(
		input: Option,
		expected: Option,
		_test_parameters := [
			[Option.Some(Option.Some(Option.Some(6))), Option.Some(Option.Some(6))],
			[Option.Some(Option.Some(6)), Option.Some(6)],
			[Option.Some(Option.None), Option.None],
			[Option.None, Option.None],
		],
):
	assert_that(input.flatten()).is_equal(expected)


func test_ok_or(
		input: Option,
		default: Variant,
		expected: Result,
		_test_parameters := [
			[Option.Some("foo"), "uh-oh!", Result.Ok("foo")],
			[Option.None, 0, Result.Err(0)],
		],
):
	assert_that(input.ok_or(default)).is_equal(expected)


func test_ok_or_call(
		input: Option,
		callable: Callable,
		expected: Result,
		_test_parameters := [
			[Option.Some(1), _never_gets_called, Result.Ok(1)],
			[Option.None, identity.bind(2), Result.Err(2)],
		],
):
	assert_that(input.ok_or_call(callable)).is_equal(expected)


func test_transpose(
		input: Option,
		expected: Result,
		_test_parameters := [
			[Option.None, Result.Ok(Option.None)],
			[Option.Some(Result.Ok(5)), Result.Ok(Option.Some(5))],
			[Option.Some(Result.Err("SomeErr")), Result.Err("SomeErr")],
		],
):
	assert_that(input).is_equal(expected.transpose())
	assert_that(input.transpose()).is_equal(expected)
	assert_that(input.transpose().transpose()).is_equal(input)


func test_transpose_with_non_result_value():
	assert_that(Option.Some(42).transpose()).is_equal(Result.Err(Option.ERR_ILLEGAL_TRANSPOSE))


func test_not_null(
		x: Variant,
		expected: Option,
		_test_parameters := [
			[null, Option.None],
			[42, Option.Some(42)],
			["", Option.Some("")],
			[false, Option.Some(false)],
			[0, Option.Some(0)],
			[[], Option.Some([])],
		],
):
	assert_that(Option.not_null(x)).is_equal(expected)


func test_valid_instance(
		input: Variant,
		is_some_expected: bool,
		_test_parameters := [
			[null, false],
			[42, false],
			[Vector3.ONE, false],
			[auto_free(Node.new()), true],
			[auto_free(CustomClass.new(42)), true],
		],
):
	var output := Option.valid_instance(input)
	assert_bool(output.is_some()).is_equal(is_some_expected)
	if is_some_expected:
		assert_that(output.unwrap()).is_equal(input)


func test_map_member(
		input: Option,
		member_name: StringName,
		expected: Option,
		_test_parameters := [
			[Option.None, &"prop", Option.None],
			[Option.Some(auto_free(CustomClass.new(42))), &"prop", Option.Some(42)],
			[Option.Some(auto_free(CustomClass.new(42))), &"unknown_prop", Option.None],
			[Option.Some(auto_free(Node.new())), &"process_mode", Option.Some(PROCESS_MODE_INHERIT)],
		],
):
	assert_that(input.map_member(member_name)).is_equal(expected)


func test_map_method_call(
		input: Option,
		method_name: StringName,
		arguments: Array,
		expected: Option,
		_test_parameters := [
			[Option.None, &"mul_by", [2], Option.None],
			[Option.Some(auto_free(CustomClass.new(42))), &"mul_by", [2], Option.Some(84)],
			[Option.Some(auto_free(CustomClass.new(42))), &"mul_by", [], Option.None],
			[Option.Some(auto_free(CustomClass.new(42))), &"unknown_method", [], Option.None],
		],
):
	assert_that(input.map_method_call.bindv(arguments).call(method_name)).is_equal(expected)


func test_map_member_or(
		input: Option,
		default: Variant,
		member_name: StringName,
		expected: Variant,
		_test_parameters := [
			[Option.None, "default", &"prop", "default"],
			[Option.Some(auto_free(CustomClass.new(42))), -1, &"prop", 42],
			[Option.Some(auto_free(CustomClass.new(42))), -1, &"unknown_prop", -1],
		],
):
	assert_that(input.map_member_or(default, member_name)).is_equal(expected)


func test_map_method_call_or(
		input: Option,
		default: Variant,
		method_name: StringName,
		arguments: Array,
		expected: Variant,
		_test_parameters := [
			[Option.None, -1, &"mul_by", [2], -1],
			[Option.Some(auto_free(CustomClass.new(42))), -1, &"mul_by", [2], 84],
			[Option.Some(auto_free(CustomClass.new(42))), -1, &"mul_by", [], -1],
			[Option.Some(auto_free(CustomClass.new(42))), -1, &"unknown_method", [], -1],
		],
):
	assert_that(input.map_method_call_or.bindv(arguments).call(default, method_name)).is_equal(expected)


func test_map_member_or_call(
		input: Option,
		default_provider: Callable,
		member_name: StringName,
		expected: Variant,
		_test_parameters := [
			[Option.None, identity.bind(0), &"prop", 0],
			[Option.Some(auto_free(CustomClass.new(1))), _never_gets_called, &"prop", 1],
			[Option.Some(auto_free(CustomClass.new(1))), identity.bind(0), &"unknown_prop", 0],
		],
):
	assert_that(input.map_member_or_call(default_provider, member_name)).is_equal(expected)


func test_map_method_call_or_call(
		input: Option,
		default_provider: Callable,
		method_name: StringName,
		arguments: Array,
		expected: Variant,
		_test_parameters := [
			[Option.None, identity.bind(0), &"mul_by", [2], 0],
			[Option.Some(auto_free(CustomClass.new(1))), _never_gets_called, &"mul_by", [2], 2],
			[Option.Some(auto_free(CustomClass.new(1))), identity.bind(0), &"mul_by", [], 0],
			[Option.Some(auto_free(CustomClass.new(1))), identity.bind(0), &"unknown_method", [], 0],
		],
):
	assert_that(input.map_method_call_or_call.bindv(arguments).call(default_provider, method_name)).is_equal(expected)


func test_keep_when_member(
		input: Option,
		member_name: StringName,
		keep: bool,
		_test_parameters := [
			[Option.None, &"prop", false],
			[Option.Some(auto_free(CustomClass.new(0))), &"prop", false],
			[Option.Some(auto_free(CustomClass.new(42))), &"prop", true],
			[Option.Some(auto_free(CustomClass.new(42))), &"unknown_prop", false],
		],
):
	var expected: Option = input if keep else Option.None
	assert_that(input.keep_when_member(member_name)).is_equal(expected)


func test_keep_when_method_call(
		input: Option,
		method_name: StringName,
		arguments: Array,
		keep: bool,
		_test_parameters := [
			[Option.None, &"mul_by", [2], false],
			[Option.Some(auto_free(CustomClass.new(0))), &"mul_by", [2], false],
			[Option.Some(auto_free(CustomClass.new(42))), &"mul_by", [2], true],
			[Option.Some(auto_free(CustomClass.new(42))), &"mul_by", [], false],
			[Option.Some(auto_free(CustomClass.new(42))), &"unknown_method", [], false],
		],
):
	var expected: Option = input if keep else Option.None
	assert_that(input.keep_when_method_call.bindv(arguments).call(method_name)).is_equal(expected)


func test_drop_when_member(
		input: Option,
		member_name: StringName,
		keep: bool,
		_test_parameters := [
			[Option.None, &"prop", false],
			[Option.Some(auto_free(CustomClass.new(0))), &"prop", true],
			[Option.Some(auto_free(CustomClass.new(42))), &"prop", false],
			[Option.Some(auto_free(CustomClass.new(42))), &"unknown_prop", true],
		],
):
	var expected: Option = input if keep else Option.None
	assert_that(input.drop_when_member(member_name)).is_equal(expected)


func test_drop_when_method_call(
		input: Option,
		method_name: StringName,
		arguments: Array,
		keep: bool,
		_test_parameters := [
			[Option.None, &"mul_by", [2], false],
			[Option.Some(auto_free(CustomClass.new(0))), &"mul_by", [2], true],
			[Option.Some(auto_free(CustomClass.new(42))), &"mul_by", [2], false],
			[Option.Some(auto_free(CustomClass.new(42))), &"mul_by", [], true],
			[Option.Some(auto_free(CustomClass.new(42))), &"unknown_method", [], true],
		],
):
	var expected: Option = input if keep else Option.None
	assert_that(input.drop_when_method_call.bindv(arguments).call(method_name)).is_equal(expected)


func test_and_then_member(
		input: Option,
		member_name: StringName,
		expected: Option,
		_test_parameters := [
			[Option.None, &"inner_opt", Option.None],
			[Option.Some(auto_free(CustomClass.new(0, Option.Some(42)))), &"inner_opt", Option.Some(42)],
			[Option.Some(auto_free(CustomClass.new(0, Option.None))), &"inner_opt", Option.None],
			[Option.Some(auto_free(CustomClass.new(0))), &"unknown_prop", Option.None],
		],
):
	assert_that(input.and_then_member(member_name)).is_equal(expected)


func test_and_then_method_call(
		input: Option,
		method_name: StringName,
		arguments: Array,
		expected: Option,
		_test_parameters := [
			[Option.None, &"get_opt", [Option.Some(42)], Option.None],
			[Option.Some(auto_free(CustomClass.new(0))), &"get_opt", [Option.Some(42)], Option.Some(42)],
			[Option.Some(auto_free(CustomClass.new(0))), &"get_opt", [Option.None], Option.None],
			[Option.Some(auto_free(CustomClass.new(0))), &"unknown_method", [], Option.None],
		],
):
	assert_that(input.and_then_method_call.bindv(arguments).call(method_name)).is_equal(expected)


func test_ok_or_else(
		input: Option,
		other: Result,
		expected: Result,
		_test_parameters := [
			[Option.Some("foo"), Result.Err("ignored"), Result.Ok("foo")],
			[Option.None, Result.Err("uh-oh"), Result.Err("uh-oh")],
			[Option.None, Result.Ok(42), Result.Ok(42)],
		],
):
	assert_that(input.ok_or_else(other)).is_equal(expected)


func test_ok_or_else_call(
		input: Option,
		callable: Callable,
		expected: Result,
		_test_parameters := [
			[Option.Some(1), _never_gets_called, Result.Ok(1)],
			[Option.None, Result.Err.bind(2), Result.Err(2)],
			[Option.None, Result.Ok.bind(2), Result.Ok(2)],
		],
):
	assert_that(input.ok_or_else_call(callable)).is_equal(expected)


func test_flatten_with_non_option_value():
	var input := Option.Some(42)
	assert_that(input.flatten()).is_equal(input)


func double(x: int) -> int:
	return x * 2


func is_positive(x: int) -> bool:
	return x > 0


func identity(x: Variant) -> Variant:
	return x


func always_none(..._arguments: Array) -> Option:
	return Option.None


func _never_gets_called(..._arguments: Array) -> Variant:
	fail("callback must not be called")
	return null


class CustomClass:
	var prop: int
	var inner_opt: Option


	func _init(value: int, opt: Option = null) -> void:
		prop = value
		inner_opt = opt if opt != null else Option.None


	func mul_by(x: int) -> int:
		return prop * x


	func get_opt(opt: Option) -> Option:
		return opt
