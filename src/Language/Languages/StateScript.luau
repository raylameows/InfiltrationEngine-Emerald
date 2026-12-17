local Settings = require(`../../Shared/Settings`)

local expressionChars = {
	Parenthesis = {"(", ")"},
	Bitwise = {"&&", "||", "!"},
	Comparisons = {"<=", ">=", "<", ">", "==", "~="},
	Math = {"+", "-", "*", "/", "^", "%"},
	Functions = {"RNG", "FLOOR", "CEIL", "HASH", "MATCH"},
}

local function CheckLineStart(chars: {string}, index: number): boolean
	index -= 1
	while index > 0 and string.find(chars[index], "[ \t%*]") do
		index -= 1
	end
	return index <= 0 or chars[index] == "\n"
end

local function GetExpressionChars(): {string}
	local returnChars = {}
	for setting, chars in pairs(expressionChars) do
		if not Settings:Get(`Color{setting}`) then continue end
		table.move(chars, 1, #chars, #returnChars + 1, returnChars)
	end
	return returnChars
end

local function IsExpressionChar(chars: {string}, index: number): number?
	local endIndex
	for exprCharId, exprChar in ipairs(GetExpressionChars()) do
		endIndex = index + exprChar:len() - 1
		if endIndex <= #chars and exprChar == table.concat(chars, "", index, index + exprChar:len() - 1) then
			return endIndex
		end
	end
end

return {
	Instances = {
		{
			{`Attribute`, `Type`, `StateScript`},
			{`Property`, `ClassName`, `BoolValue`}
		},
		{
			{`Property`, `Name`, `StateScriptPart`},
			{`Check`, `IsA`, `BasePart`}
		},
	},
	Tokens = {
		`Preprocessor`,
		`String`,
		`Expr`,
		`Private`,
		`Command`,
		`Label`,
		`Whitespace`,
		`Newline`,
		`Number`,
		`Base`,
		`Comment`,
		`ExtensionCommand`,
		`Expression`
	},
	Rules = function(chars: {string}, ReadUntil: ({string}, number, {string}?, boolean?) -> (string, number))
		return function(index: number, context: {string})
			local char = chars[index]
			local prev = chars[index - 1]
			local next = chars[index + 1]
			local isLineStart = CheckLineStart(chars, index)
			local currentContext = context[#context]
			local isExpression = currentContext and currentContext:sub(1, 10) == `Expression`
			
			if isLineStart and char == `*` then
				index += 1
				return `Preprocessor`, char, index
			elseif isLineStart and char == `:` then
				local full
				full, index = ReadUntil(chars, index)
				return `Label`, full, index
			elseif char == `[` and isExpression then
				table.insert(context, `String`)
				index += 1
				return `Expr`, char, index
			elseif char == `[` and not currentContext then
				table.insert(context, `ExpressionSquare`)
				index += 1
				return `String`, char, index
			elseif char == "{" and currentContext == `String` then
				table.insert(context, `ExpressionCurly`)
				index += 1
				return `String`, char, index
			elseif char == "{" then
				table.insert(context, `ExpressionPre`)
				index += 1
				return `Expression`, char, index
			elseif char == "}" and currentContext == `ExpressionCurly` or char == `]` and currentContext == `ExpressionSquare` then
				table.remove(context)
				index += 1
				return `String`, char, index
			elseif char == "}" and currentContext == `ExpressionPre` then
				table.remove(context)
				index += 1
				return `Expression`, char, index
			elseif char == `]` and currentContext == `String` then
				table.remove(context)
				index += 1
				return `Expr`, char, index
			elseif char == `\n` then
				index += 1
				return `Newline`, char, index
			elseif char == ` ` or char == `\t` then
				index += 1
				return `Whitespace`, char, index
			elseif currentContext == `String` then
				local full
				full, index = ReadUntil(chars, index)
				return `Expr`, full, index
			elseif char == `#` and not isLineStart then
				local full
				full, index = ReadUntil(chars, index)
				return `Private`, full, index
			elseif char == "(" and Settings:Get(`ColorParenthesis`) and isExpression then
				index += 1
				return `String`, char, index
			elseif char == "(" then
				index += 1
				return `Base`, char, index
			elseif tonumber(char) or char == "-" and tonumber(next) then
				local full
				full, index = ReadUntil(chars, index)
				return `Number`, full, index
			elseif isLineStart and char == `;` then
				local full
				full, index = ReadUntil(chars, index, {`\n`})
				return `Comment`, full, index
			elseif isLineStart and char == `#` then
				local full
				full, index = ReadUntil(chars, index)
				return `ExtensionCommand`, full, index
			elseif isLineStart then
				local full
				full, index = ReadUntil(chars, index)
				return `Command`, full, index
			elseif isExpression and IsExpressionChar(chars, index) or char == "!" and not currentContext then
				local endIndex = IsExpressionChar(chars, index)
				local full = table.concat(chars, "", index, endIndex)
				index = endIndex + 1
				return `String`, full, index
			else
				local full
				full, index = ReadUntil(chars, index)
				return `Base`, full, index
			end
		end
	end,
	Commands = {
		[`INIT`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`KILL`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`INC`] = {
			Aliases = {`INCREMENT`},
			Arguments = {},
			Style = `CommandColor`
		},
		[`DEC`] = {
			Aliases = {`DECREMENT`},
			Arguments = {},
			Style = `CommandColor`
		},
		[`SET`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`ALLOC`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`ALLOCARRAY`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`GOTO`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`CALL`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`CALLIF`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`RETURN`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`THREAD`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`PUSH`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`POP`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`PEEK`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`WAIT`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`WAITHEARTBEAT`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`WAITFOR`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`WAITFORCHANGE`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`SHUFFLE`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`GUID`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`LERP`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`CFR`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`CFRANGLES`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`CFRDEGREES`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`CFRINV`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`CFRCOPY`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`MOVETO`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`ANIMATE`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`ANIMATECUBIC`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`COPYTO`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`DELETE`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`DELETEALL`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`SPAWNBOT`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`INITSTATECOMP`] = {
			Arguments = {},
			Style = `CommandColor`
		},
		[`SCRIPTHASH`] = {
			Arguments = {},
			Style = `CommandColor`
		},
	}
}